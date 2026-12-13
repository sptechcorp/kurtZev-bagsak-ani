import 'dart:async';

import '../models/geo_point.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;
import '../utils/media_url.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_item.dart';
import 'api_service.dart';
import 'supabase_auth_service.dart';
import 'meetup_location_service.dart';
import 'notification_service.dart';
import 'buyer_subscription_service.dart';
import 'cart_service.dart';
import 'order_service.dart';
import 'product_service.dart';
import 'subscription_service.dart';
import 'package:bagsak_ani/localization/l10n.dart';

/// * [signedIn] -- the user is logged in.
/// * [verifyEmail] -- the account exists, unconfirmed; Supabase emailed the
///   confirmation link ([AuthProvider.verificationEmailSent]) and the
///   verification screen finishes the sign-in once it was opened.
/// * [logInToContinue] -- the account exists; the user should log in.
enum RegistrationOutcome { signedIn, verifyEmail, logInToContinue }

/// What the Security settings can show and offer for the signed-in account.
/// Contains no tokens or internal identifiers.
class SecurityStatus {
  const SecurityStatus({
    required this.email,
    required this.emailVerified,
    required this.authSession,
    required this.passwordSignIn,
    this.googleSignIn = false,
    this.serverPasswordSignIn = false,
  });

  final String? email;
  final bool emailVerified;

  /// This device is signed in to Supabase, so the account controls
  /// (password, confirmation email) can be used. False for an older session
  /// made with a Django-only password; logging in again fixes that.
  final bool authSession;

  /// The account signs in with email and password.
  final bool passwordSignIn;

  /// The account signs in with Google.
  final bool googleSignIn;

  /// No Supabase session, but the account has a BagsakAni password the
  /// server checks itself (staff, accounts made before Supabase): it is
  /// changed through `/api/auth/password/change/`.
  final bool serverPasswordSignIn;
}

/// The account types a new user can pick on the sign-up screen, as the
/// backend's `role` values. ADMIN is never offered or accepted.
class AccountRole {
  static const String buyer = 'BUYER';
  static const String seller = 'SELLER';
  static const List<String> registrable = [buyer, seller];
}

/// The email is not confirmed yet: Supabase emailed a confirmation link
/// ([verificationSent]); once it was opened, the verification screen signs
/// in ([AuthProvider.completeEmailVerification]).
class EmailVerificationRequired extends ApiException {
  final String email;

  /// Whether the confirmation email was just sent (false when it was not;
  /// the screen then offers to send one).
  final bool verificationSent;

  EmailVerificationRequired(this.email, {this.verificationSent = false})
      : super(l10n.pleaseVerifyYourEmailAddressTo, statusCode: 403);
}

/// Centralized authentication and mode-switching provider.
/// Tracks unified user account, dual buyer/seller capabilities,
/// persistent session, and active viewing mode ('buyer' or 'seller').
class AuthProvider extends ChangeNotifier {
  AuthProvider({SupabaseAuthService? authService})
      : _auth = authService ?? supabaseAuthService {
    apiService.sessionRecovery = _recoverDjangoSession;
    apiService.onSessionLost = _handleSessionLost;
    apiService.onPasswordChangeRequired = _handlePasswordChangeRequired;
  }

  /// Called when this account must choose its own password before anything
  /// else (it signed in with a temporary one the owner set); the app opens
  /// "Choose your own password" ([mustChangePassword]).
  VoidCallback? onPasswordChangeRequired;

  /// The server refused a request because the account is still on a
  /// temporary password (403 `password_change_required`): remember it and
  /// open "Choose your own password" once.
  void _handlePasswordChangeRequired() {
    if (!_isLoggedIn || _sessionChanging || mustChangePassword) return;
    _currentUser = {...?_currentUser, 'must_change_password': true};
    notifyListeners();
    onPasswordChangeRequired?.call();
  }

  /// Called after this device was signed out because its session ended
  /// elsewhere (see [_handleSessionLost]); the app opens the login screen.
  VoidCallback? onSessionEnded;

  bool _endingLostSession = false;

  /// The server refused this device's session and it could not be renewed,
  /// e.g. after a password reset on another device. Signs out here too,
  /// once, instead of leaving every screen failing with "session expired".
  Future<void> _handleSessionLost() async {
    if (!_isLoggedIn || _sessionChanging || _endingLostSession) return;
    _endingLostSession = true;
    try {
      await logout();
      onSessionEnded?.call();
    } finally {
      _endingLostSession = false;
    }
  }

  /// True while login, sign-up or logout is changing the session; the
  /// background session recovery stays out of the way meanwhile.
  bool _sessionChanging = false;

  static const String _keyCurrentMode = 'bagsakani_current_mode';

  final SupabaseAuthService _auth;

  Map<String, dynamic>? _currentUser;
  bool _isLoggedIn = false;
  bool _isSeller = false;
  String _sellerStatus = 'NONE';
  Map<String, dynamic>? _sellerProfile;
  String _currentMode = 'buyer'; // 'buyer' or 'seller'
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isSeller => _isSeller;
  String get sellerStatus => _sellerStatus;
  Map<String, dynamic>? get sellerProfile => _sellerProfile;
  String get currentMode => _currentMode;
  bool get isBuyerMode => _currentMode == 'buyer';
  bool get isSellerMode => _currentMode == 'seller';
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// The signed-in account's id, or null when signed out.
  int? get userId {
    final raw = _currentUser?['id'];
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '');
  }

  String get displayName {
    if (_currentUser != null && _currentUser!['name'] != null) {
      return _currentUser!['name'].toString();
    }
    return 'User';
  }

  String get email {
    if (_currentUser != null && _currentUser!['email'] != null) {
      return _currentUser!['email'].toString();
    }
    return '';
  }

  String get phone {
    if (_currentUser != null && _currentUser!['phone'] != null) {
      return _currentUser!['phone'].toString();
    }
    return '';
  }

  /// The account signed in with a temporary password the owner set; it must
  /// choose its own ([chooseOwnPassword]) before anything else.
  bool get mustChangePassword => _currentUser?['must_change_password'] == true;

  /// True only when the backend says [phone] was confirmed -- by the town
  /// office (MAO) when it checks the farmer, never by a paid text message.
  bool get phoneVerified => _currentUser?['phone_verified'] == true;

  /// The signed-in user's own profile picture, resolved to a loadable URL.
  ///
  /// Empty means "this account has no profile picture" — callers show the
  /// BagsakAni blank avatar and never substitute another image.
  String get profileImageUrl {
    if (_currentUser == null) return '';
    return resolveMediaUrl(_currentUser!['profile_image']?.toString());
  }

  bool get hasProfileImage => profileImageUrl.isNotEmpty;

  /// The seller's shop photo, resolved the same way. Empty when unset.
  String get shopImageUrl {
    if (_sellerProfile == null) return '';
    return resolveMediaUrl(_sellerProfile!['shop_image']?.toString());
  }

  /// The seller's own stored banner, resolved the same way. Empty when unset.
  /// The owner always gets it back, even while buyers cannot see it.
  String get shopBannerUrl {
    if (_sellerProfile == null) return '';
    return resolveMediaUrl(_sellerProfile!['banner_image']?.toString());
  }

  String get shopName {
    if (_sellerProfile != null && _sellerProfile!['shop_name'] != null && _sellerProfile!['shop_name'].toString().isNotEmpty) {
      return _sellerProfile!['shop_name'].toString();
    }
    return '';
  }

  String get ownerName {
    if (_sellerProfile != null && _sellerProfile!['owner_name'] != null && _sellerProfile!['owner_name'].toString().isNotEmpty) {
      return _sellerProfile!['owner_name'].toString();
    }
    return displayName;
  }

  String get sellerTypeDisplay {
    if (_sellerProfile != null && _sellerProfile!['seller_type_display'] != null && _sellerProfile!['seller_type_display'].toString().isNotEmpty) {
      return _sellerProfile!['seller_type_display'].toString();
    }
    if (_sellerProfile != null && _sellerProfile!['seller_type'] == 'BUSINESS') {
      return l10n.agriBusinessCooperative;
    }
    return l10n.individualLocalFarmer;
  }

  String get produceType {
    if (_sellerProfile != null && _sellerProfile!['produce_type'] != null) {
      return _sellerProfile!['produce_type'].toString();
    }
    return '';
  }

  String get sellerAddress {
    if (_sellerProfile != null && _sellerProfile!['address'] != null && _sellerProfile!['address'].toString().isNotEmpty) {
      return _sellerProfile!['address'].toString();
    }
    return '';
  }

  /// The seller's own store pin, when they have saved one. Used to show their
  /// farm alongside a buyer's drop-off on the order map.
  GeoPoint? get sellerLocation {
    if (_sellerProfile == null) return null;
    return GeoPoint.tryParse(
      _sellerProfile!['latitude'],
      _sellerProfile!['longitude'],
    );
  }

  /// The store's own contact number. Empty when the seller has not set one —
  /// it never falls back to the account's personal phone, so saving the store
  /// can never copy buyer information into the public store profile.
  String get sellerPhone {
    if (_sellerProfile != null && _sellerProfile!['phone'] != null && _sellerProfile!['phone'].toString().isNotEmpty) {
      return _sellerProfile!['phone'].toString();
    }
    return '';
  }

  String get sellerDescription {
    if (_sellerProfile != null && _sellerProfile!['description'] != null) {
      return _sellerProfile!['description'].toString();
    }
    return '';
  }

  String? get rejectionReason {
    if (_sellerProfile != null && _sellerProfile!['rejection_reason'] != null) {
      return _sellerProfile!['rejection_reason'].toString();
    }
    return null;
  }

  /// The account type stored on the backend (`BUYER`, `SELLER` or `ADMIN`),
  /// read from the server's user payload, never from local UI state.
  String get accountRole =>
      (_currentUser?['role'] ?? AccountRole.buyer).toString().toUpperCase();

  /// Signed up as a seller (or approved as one). Only picks the starting
  /// experience; seller features still need an approved application.
  bool get registeredAsSeller => accountRole == AccountRole.seller;

  /// Signed up as a seller but has not sent the seller application yet, so
  /// the seller setup should be shown instead of skipped.
  bool get needsSellerOnboarding => registeredAsSeller && !hasSellerApplication;

  /// The mode to open when no mode was saved on this device (a fresh login):
  /// approved sellers who signed up as sellers start in Seller Mode.
  String _defaultModeFor(String? savedMode) {
    if (savedMode == 'seller' || savedMode == 'buyer') {
      return (_isSeller && savedMode == 'seller') ? 'seller' : 'buyer';
    }
    return (_isSeller && registeredAsSeller) ? 'seller' : 'buyer';
  }

  bool get isSellerApproved => _sellerStatus == 'APPROVED';
  bool get isSellerPending => _sellerStatus == 'PENDING';
  bool get isSellerRejected => _sellerStatus == 'REJECTED';
  bool get hasSellerApplication => _sellerStatus != 'NONE' && _sellerStatus.isNotEmpty;

  /// Refreshes user and seller profile from the backend
  Future<void> refreshProfile() async {
    try {
      final profileResponse = await apiService.get('/api/users/me/');
      if (profileResponse is Map<String, dynamic>) {
        _updateUserData(profileResponse);
        await apiService.saveUser(profileResponse);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error refreshing profile: $e');
    }
    await subscriptionService.syncWithBackend();
  }

  /// Updates seller profile on backend and updates local AuthProvider state
  Future<void> updateSellerProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.patch('/api/sellers/me/', body: data);
      if (response is Map<String, dynamic>) {
        if (_sellerProfile != null) {
          _sellerProfile!.addAll(response);
        } else {
          _sellerProfile = Map<String, dynamic>.from(response);
        }
        if (_currentUser != null) {
          _currentUser!['seller_profile'] = _sellerProfile;
          await apiService.saveUser(_currentUser!);
        }
      }
    } catch (e) {
      debugPrint('Error updating seller profile: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Saves the account's own name and phone (the fields the backend lets a
  /// user change). Throws on failure so the screen never claims a save that
  /// did not happen.
  Future<void> updateAccountProfile({
    required String name,
    required String phone,
  }) async {
    final response = await apiService.patch(
      '/api/users/me/',
      body: {'name': name, 'phone': phone},
    );
    if (response is Map<String, dynamic>) {
      _updateUserData(response);
      await apiService.saveUser(response);
      notifyListeners();
    }
  }

  // ============================================================
  // PROFILE PICTURE
  // ============================================================

  /// Uploads a profile picture the user actually picked or captured.
  ///
  /// Only ever called with real image bytes: no placeholder, blank avatar or
  /// stand-in file is ever sent to the backend. The updated user payload is
  /// written back so every screen picks the new photo up immediately.
  Future<void> updateProfileImage({
    required Uint8List bytes,
    String? filename,
  }) async {
    if (bytes.isEmpty) {
      throw ArgumentError('updateProfileImage requires real image bytes.');
    }

    final response = await apiService.multipartRequest(
      method: 'PATCH',
      endpoint: '/api/users/me/',
      fileField: 'profile_image',
      fileBytes: bytes,
      fileName: (filename != null && filename.isNotEmpty) ? filename : 'profile.jpg',
    );

    if (response is Map<String, dynamic>) {
      _updateUserData(response);
      await apiService.saveUser(response);
      notifyListeners();
    }
  }

  /// Clears the profile picture, on an explicit "remove photo" action only.
  ///
  /// Sends an explicit null so the backend field becomes empty. A normal
  /// profile edit that simply leaves the photo alone never reaches this.
  Future<void> removeProfileImage() async {
    final response = await apiService.patch(
      '/api/users/me/',
      body: {'profile_image': null},
    );

    if (response is Map<String, dynamic>) {
      _updateUserData(response);
      await apiService.saveUser(response);
      notifyListeners();
    }
  }

  // ============================================================
  // STORE PHOTO (seller side)
  // ============================================================

  /// Uploads the store's photo to the seller profile. Kept apart from
  /// [updateProfileImage] so Seller Mode never replaces the account's personal
  /// (buyer) photo, and Buyer Mode never replaces the store photo.
  Future<void> updateShopImage({
    required Uint8List bytes,
    String? filename,
  }) async {
    if (bytes.isEmpty) {
      throw ArgumentError('updateShopImage requires real image bytes.');
    }

    final response = await apiService.multipartRequest(
      method: 'PATCH',
      endpoint: '/api/sellers/me/',
      fileField: 'shop_image',
      fileBytes: bytes,
      fileName: (filename != null && filename.isNotEmpty) ? filename : 'store.jpg',
    );
    await _applySellerProfileResponse(response);
  }

  /// Clears the store photo only; the personal account photo is untouched.
  Future<void> removeShopImage() async {
    final response = await apiService.patch(
      '/api/sellers/me/',
      body: {'shop_image': null},
    );
    await _applySellerProfileResponse(response);
  }

  // ============================================================
  // STORE BANNER (seller side, Pro / Premium)
  // ============================================================

  /// Re-reads the seller's own profile (GET /api/sellers/me/) so the banner,
  /// follower figures and plan shown on the shop profile are the server's.
  Future<void> refreshSellerProfile() async {
    final response = await apiService.get('/api/sellers/me/');
    await _applySellerProfileResponse(response);
  }

  /// Uploads a new store banner, replacing any existing one. The backend
  /// validates the file and refuses it without the store customization
  /// feature; either error is rethrown for the caller to show.
  Future<void> updateShopBanner({
    required Uint8List bytes,
    String? filename,
  }) async {
    if (bytes.isEmpty) {
      throw ArgumentError('updateShopBanner requires real image bytes.');
    }

    final response = await apiService.multipartRequest(
      method: 'PATCH',
      endpoint: '/api/sellers/me/',
      fileField: 'banner_image',
      fileBytes: bytes,
      fileName: (filename != null && filename.isNotEmpty) ? filename : 'banner.jpg',
    );
    await _applySellerProfileResponse(response);
  }

  /// Clears the store banner, on an explicit "remove banner" action only.
  Future<void> removeShopBanner() async {
    final response = await apiService.patch(
      '/api/sellers/me/',
      body: {'banner_image': null},
    );
    await _applySellerProfileResponse(response);
  }

  Future<void> _applySellerProfileResponse(dynamic response) async {
    if (response is! Map<String, dynamic>) return;
    if (_sellerProfile != null) {
      _sellerProfile!.addAll(response);
    } else {
      _sellerProfile = Map<String, dynamic>.from(response);
    }
    if (_currentUser != null) {
      _currentUser!['seller_profile'] = _sellerProfile;
      await apiService.saveUser(_currentUser!);
    }
    notifyListeners();
  }

  // ============================================================
  // SESSION INITIALIZATION & RESTORATION
  // ============================================================

  /// Called at app launch to validate and restore persistent session
  Future<bool> initSession() async {
    _isLoading = true;
    _errorMessage = null;

    try {
      var token = await apiService.getAccessToken();
      // Supabase restored its session while it initialized (on the web this
      // includes Google or an email link that just came back to the site).
      final supabaseEmail = await _restoredSupabaseEmail();

      if ((token == null || token.isEmpty) && supabaseEmail != null) {
        // Signed in to Supabase but no Django session yet: build it now, or
        // end the Supabase session so the two never disagree. A new account
        // that still needs its name, birth date or type keeps the Supabase
        // session for the "finish your profile" screen.
        try {
          await _exchange();
          token = await apiService.getAccessToken();
        } on NetworkException {
          // Offline: leave Supabase as is; logging in can finish later.
        } on ApiException catch (e) {
          if (e.errorCode != 'PROFILE_REQUIRED') await _signOutSupabase();
        } catch (_) {
          await _signOutSupabase();
        }
      }

      if (token == null || token.isEmpty) {
        _isLoggedIn = false;
        _currentUser = null;
        _isSeller = false;
        _currentMode = 'buyer';
        _isInitialized = true;
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Restore saved mode preference
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_keyCurrentMode);

      // Load user profile from backend to verify valid token
      try {
        final profileResponse = await apiService.get('/api/users/me/');
        if (profileResponse is Map<String, dynamic>) {
          _updateUserData(profileResponse);
          await apiService.saveUser(profileResponse);

          // A Supabase session for a different account than the Django one
          // is stale; the Django session is the one the app uses.
          final djangoEmail = (profileResponse['email'] ?? '').toString().toLowerCase();
          if (supabaseEmail != null && djangoEmail.isNotEmpty && supabaseEmail != djangoEmail) {
            await _signOutSupabase();
          }

          // Restore the saved mode (seller only while still approved).
          _currentMode = _defaultModeFor(savedMode);

          _isLoggedIn = true;
          _isInitialized = true;
          _isLoading = false;
          notifyListeners();

          // The plan is always re-read from the server, never restored locally.
          // Register device token and fetch notifications after session restored.
          _startAccountSync('initSession');

          return true;
        }
      } catch (e) {
        // If /api/users/me/ failed due to 401, ApiService already attempted refresh.
        // If still unauthenticated, clear session.
        debugPrint('Failed to validate session with server: $e');
        if (e is UnauthorizedException) {
          await logout();
          return false;
        }

        // Offline / fallback restore from cached user data
        final cachedUser = await apiService.getUser();
        if (cachedUser != null) {
          _updateUserData(cachedUser);
          _currentMode = _defaultModeFor(savedMode);
          _isLoggedIn = true;
          _isInitialized = true;
          _isLoading = false;
          notifyListeners();

          notificationService.registerDeviceToken().catchError((e) {
            debugPrint('Failed to register device token on cached initSession: $e');
          });
          notificationService.fetchNotifications().catchError((e) {
            debugPrint('Failed to fetch notifications on cached initSession: $e');
            return <NotificationItem>[];
          });

          return true;
        }
      }

      await logout();
      return false;
    } catch (e) {
      debugPrint('Error initializing auth session: $e');
      _isLoggedIn = false;
      _currentUser = null;
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // SUPABASE EVENTS (Google, email links, password reset link)
  // ============================================================

  StreamSubscription<AuthChangeEvent>? _authEvents;

  /// Called once Supabase is ready (main.dart). Google sign-in, the sign-up
  /// confirmation link and the password reset link finish outside the
  /// screen that started them; their events land here.
  void startListening() {
    _authEvents ??= _auth.events.listen(_onAuthEvent);
  }

  /// Supabase signed in from outside the app's own sign-in calls (Google
  /// came back, or an email link was opened) and the Django session was
  /// started -- or the new account first needs its profile
  /// ([profileRequired]). [error] is set when it could not be finished.
  /// main.dart opens the right screen.
  void Function(String? error)? onExternalSignIn;

  /// The password reset link was opened while the app was running; main.dart
  /// opens "set a new password". At start-up [recoveringPassword] says the
  /// same to the splash screen.
  VoidCallback? onPasswordRecovery;

  bool _recoveringPassword = false;

  /// The password reset link signed this device in: ask for the new password.
  bool get recoveringPassword => _recoveringPassword;

  bool _handlingExternalSignIn = false;

  Future<void> _onAuthEvent(AuthChangeEvent event) async {
    if (event == AuthChangeEvent.passwordRecovery) {
      _recoveringPassword = true;
      if (_isInitialized) onPasswordRecovery?.call();
      return;
    }
    if (event != AuthChangeEvent.signedIn) return;
    // The app's own login / sign-up calls handle their result themselves,
    // and before start-up initSession does it.
    if (!_isInitialized || _isLoggedIn || _sessionChanging || _handlingExternalSignIn) return;
    _handlingExternalSignIn = true;
    // Let the event's own call return first.
    await Future<void>.delayed(Duration.zero);
    try {
      if (_isLoggedIn || _sessionChanging || !_auth.isSignedIn) return;
      await _startSession(() => _exchange());
      onExternalSignIn?.call(null);
    } catch (e) {
      if (_profileRequired) {
        onExternalSignIn?.call(null);
      } else {
        await _signOutSupabase();
        onExternalSignIn?.call(e is ApiException ? e.message : l10n.couldNotCompleteSignInPlease);
      }
    } finally {
      _handlingExternalSignIn = false;
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================

  /// Email + password -> session -> profile.
  Future<void> login({required String email, required String password}) =>
      _startSession(() => _authenticate(email, password));

  /// Continue with Google: opens Google's page. The result comes back as a
  /// Supabase event ([onExternalSignIn]) or, on the web, when the site
  /// opens again ([initSession]).
  Future<void> signInWithGoogle() => _asApiErrors(_auth.signInWithGoogle);

  /// Runs [authenticate] (which stores the Django session and returns the
  /// login payload), then loads the profile and restores the app state.
  Future<void> _startSession(Future<Map<String, dynamic>> Function() authenticate) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> response;
      _sessionChanging = true;
      try {
        response = await authenticate();
      } finally {
        _sessionChanging = false;
      }
      final userData = response['user'] as Map<String, dynamic>?;

      if (userData != null) {
        _updateUserData(userData);

        // Fetch full profile to ensure seller details are populated
        try {
          final fullProfile = await apiService.get('/api/users/me/');
          if (fullProfile is Map<String, dynamic>) {
            _updateUserData(fullProfile);
            await apiService.saveUser(fullProfile);
          }
        } catch (_) {}

        final prefs = await SharedPreferences.getInstance();
        _currentMode = _defaultModeFor(prefs.getString(_keyCurrentMode));

        _isLoggedIn = true;

        // Plan, device token and first notifications.
        _startAccountSync('login');
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoggedIn = false;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Returns the Django login payload (`access`, `refresh`, `user`), already
  /// stored by [ApiService] exactly like a password login.
  ///
  /// Normal path: Supabase sign-in -> Supabase access token ->
  /// `/api/auth/supabase/`, which returns the Django session for the account
  /// (linking an existing account with the same confirmed email once).
  ///
  /// An account that only exists in Django (made before Supabase, e.g. the
  /// staff admin) fails the Supabase sign-in; its password is then checked
  /// by the existing `/api/auth/login/`.
  Future<Map<String, dynamic>> _authenticate(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    try {
      await _auth.loginWithEmailAndPassword(email: normalized, password: password);
    } on AuthServiceException catch (e) {
      switch (e.code) {
        case 'user-disabled':
          throw ApiException(e.message, statusCode: 403);
        case 'too-many-requests':
          throw ApiException(e.message, statusCode: 429);
        case 'network-request-failed':
          throw NetworkException(e.message);
        case 'email-not-confirmed':
          // Kept only in memory, so "I opened the link" can finish the login.
          _pendingEmail = normalized;
          _pendingPassword = password;
          _verificationEmailSent = false;
          throw EmailVerificationRequired(normalized);
        default:
          // Not a Supabase account (or Supabase unavailable): Django checks
          // the password the way it always did.
          return apiService.login(email: normalized, password: password);
      }
    }

    try {
      return await _exchange();
    } on ApiException catch (e) {
      // A new account without its profile keeps the Supabase session for
      // the "finish your profile" screen; anything else ends it.
      if (e.errorCode != 'PROFILE_REQUIRED') await _signOutSupabase();
      rethrow;
    }
  }

  // ============================================================
  // SUPABASE -> DJANGO
  // ============================================================

  bool _profileRequired = false;
  List<String> _missingProfile = const [];

  /// Signed in to Supabase, but the BagsakAni account does not exist yet and
  /// needs [missingProfile] (`name`, `birth_date`, `role`) first: show
  /// "finish your profile", then [completeProfile].
  bool get profileRequired => _profileRequired;
  List<String> get missingProfile => _missingProfile;

  /// What sign-up saved on the Supabase account, sent along so the first
  /// sign-in (possibly on another device, after the email link) can create
  /// the BagsakAni account without asking again.
  Map<String, dynamic> _profileFromMetadata() {
    final meta = _auth.userMetadata;
    final role = meta['role']?.toString().toUpperCase();
    // Google gives full_name (often name too): with it, a new Google
    // account needs no extra screen.
    final name = (meta['name'] ?? meta['full_name'])?.toString().trim();
    final birthDate = meta['birth_date']?.toString().trim();
    return {
      if (name != null && name.isNotEmpty) 'name': name,
      // Accounts started by older app builds still carry these.
      if (role != null && AccountRole.registrable.contains(role)) 'role': role,
      if (birthDate != null && birthDate.isNotEmpty) 'birth_date': birthDate,
    };
  }

  /// Trades the Supabase session for the Django one. Throws
  /// [NetworkException] offline and [ApiException] otherwise; on
  /// `PROFILE_REQUIRED` it sets [profileRequired] first.
  Future<Map<String, dynamic>> _exchange({
    Map<String, dynamic>? profile,
    bool persistSession = true,
    bool renewOnUnauthorized = true,
    bool forceRefresh = false,
  }) async {
    final String? token;
    try {
      token = await _auth.getAccessToken(forceRefresh: forceRefresh);
    } on AuthServiceException catch (e) {
      if (e.code == 'network-request-failed') throw NetworkException(e.message);
      throw ApiException(e.message, statusCode: 401);
    }
    if (token == null || token.isEmpty) {
      throw ApiException(l10n.couldNotCompleteSignInPlease, statusCode: 401);
    }
    try {
      final response = await apiService.loginWithSupabase(
        token,
        // Every way into an account (sign-up, log in, Google) shows "By
        // continuing, you confirm you are 18 or older"; the server only uses
        // this when the sign-in creates the BagsakAni account.
        profile: {'adult_confirmed': true, ..._profileFromMetadata(), ...?profile},
        persistSession: persistSession,
        renewOnUnauthorized: renewOnUnauthorized,
      );
      if (_profileRequired) {
        _profileRequired = false;
        _missingProfile = const [];
      }
      return response;
    } on ApiException catch (e) {
      if (e.errorCode == 'PROFILE_REQUIRED') {
        final data = e.data;
        final missing = data is Map ? data['missing'] : null;
        _profileRequired = true;
        _missingProfile = missing is List
            ? missing.map((m) => m.toString()).toList()
            : const ['name'];
        notifyListeners();
      }
      rethrow;
    }
  }

  /// "Finish your profile" for a first sign-in whose name is unknown (Google
  /// usually gives it, so this is rare): creates the BagsakAni account and
  /// signs in.
  Future<void> completeProfile({required String name}) async {
    await _startSession(() => _exchange(profile: {
          if (name.trim().isNotEmpty) 'name': name.trim(),
        }));
  }

  /// Leaves "finish your profile" without an account: ends the Supabase
  /// session so the next person starts clean.
  Future<void> cancelProfile() async {
    _profileRequired = false;
    _missingProfile = const [];
    await _signOutSupabase();
    notifyListeners();
  }

  Future<void> _signOutSupabase() async {
    try {
      await _auth.logout();
    } catch (e) {
      debugPrint('[AuthProvider] Supabase sign-out failed: ${e.runtimeType}');
    }
  }

  Future<String?> _restoredSupabaseEmail() async {
    try {
      return (await _auth.restoredUserEmail())?.toLowerCase();
    } catch (_) {
      return null;
    }
  }

  /// Re-creates the Django session from the Supabase session, for when the
  /// Django refresh token is refused (e.g. expired after 7 days) while the
  /// Supabase session is still valid. Called by [ApiService] at most once at
  /// a time and never from its own requests, so it cannot loop.
  ///
  /// Returns true when fresh Django tokens were stored. Only continues the
  /// account already in use: if Supabase belongs to someone else, it is
  /// signed out instead. Throws [NetworkException] when offline, so the
  /// caller keeps the session rather than logging out.
  Future<bool> _recoverDjangoSession() async {
    if (_sessionChanging) return false;
    final bool signedIn;
    try {
      signedIn = _auth.isSignedIn;
    } catch (_) {
      return false;
    }
    if (!signedIn) return false;

    final Map<String, dynamic> response;
    try {
      // Opts out of renewal: this call is part of it.
      response = await _exchange(
        persistSession: false,
        renewOnUnauthorized: false,
        forceRefresh: true,
      );
    } on NetworkException {
      rethrow;
    } on ApiException {
      await _signOutSupabase(); // Supabase session revoked, disabled or expired.
      return false;
    }
    final user = response['user'];
    final access = response['access']?.toString();
    final knownId = _currentUser?['id'];
    if (user is! Map<String, dynamic> || access == null || (knownId != null && user['id'] != knownId)) {
      await _signOutSupabase();
      return false;
    }
    await apiService.saveTokens(accessToken: access, refreshToken: response['refresh']?.toString());
    await apiService.saveUser(user);
    return true;
  }

  // ============================================================
  // REGISTRATION & EMAIL CONFIRMATION
  // ============================================================

  /// Sign-up pre-check, before anything is created. Throws [ApiException]
  /// (409) `EMAIL_ALREADY_REGISTERED` when the email has an account. Any
  /// other failure is swallowed: [registerAccount] enforces the same rules.
  Future<void> checkEmailAvailable(String email) async {
    try {
      await apiService.checkEmailAvailable(email);
    } on ApiException catch (e) {
      if (e.errorCode == 'EMAIL_ALREADY_REGISTERED') rethrow;
      debugPrint('[AuthProvider] Email check skipped: ${e.statusCode ?? e.runtimeType}');
    }
  }

  bool _verificationEmailSent = false;

  /// After [RegistrationOutcome.verifyEmail]: whether the confirmation email
  /// went out (false when sending failed; the screen offers a resend).
  bool get verificationEmailSent => _verificationEmailSent;

  /// The account waiting for its email link. The password stays in memory
  /// only, so "I opened the link" can sign in; it is never stored or logged
  /// and is dropped once used or abandoned.
  String? _pendingEmail;
  String? _pendingPassword;

  /// Sends the confirmation email again.
  Future<void> resendVerificationEmail() => _asApiErrors(() async {
        final email = _pendingEmail ?? _auth.currentEmail;
        if (email == null) {
          throw ApiException(l10n.pleaseLogInAgainToGet, statusCode: 401);
        }
        await _auth.resendVerificationEmail(email);
        _verificationEmailSent = true;
      });

  /// After the user opened the confirmation link: signs in to Django exactly
  /// like a login. Throws [EmailVerificationRequired] while the link has not
  /// been opened.
  Future<void> completeEmailVerification(String email) async {
    final normalized = email.trim().toLowerCase();
    if (_isLoggedIn) return; // The link already signed this device in.
    if (_auth.isSignedIn) {
      await _startSession(() => _exchange());
      _clearPending();
      return;
    }
    final password = _pendingPassword;
    if (password == null || _pendingEmail != normalized) {
      throw ApiException(l10n.pleaseLogInToContinue, statusCode: 401);
    }
    await _startSession(() async {
      try {
        await _auth.loginWithEmailAndPassword(email: normalized, password: password);
      } on AuthServiceException catch (e) {
        if (e.code == 'email-not-confirmed') {
          throw EmailVerificationRequired(normalized, verificationSent: true);
        }
        if (e.code == 'network-request-failed') throw NetworkException(e.message);
        throw ApiException(e.message, statusCode: e.code == 'too-many-requests' ? 429 : 401);
      }
      return _exchange();
    });
    _clearPending();
  }

  /// Leaving the confirmation screen without finishing. The account stays
  /// and logs in normally once the link was opened.
  Future<void> cancelEmailVerification() async {
    _clearPending();
    if (!_isLoggedIn) await _signOutSupabase();
  }

  void _clearPending() {
    _pendingEmail = null;
    _pendingPassword = null;
  }

  /// Sign-up with Supabase Auth.
  ///
  /// Supabase creates the account and keeps [name] with it. When Supabase
  /// asks for email confirmation (the normal case) this returns
  /// [RegistrationOutcome.verifyEmail]: the BagsakAni account is created by
  /// the first sign-in after the link was opened. Otherwise the account is
  /// created and signed in right away.
  ///
  /// Everyone starts as a buyer (Sell on the home screen starts the seller
  /// application), and the sign-up screen's "By continuing, you confirm you
  /// are 18 or older" line is the age confirmation (owner 2026-12-10).
  /// [RegistrationOutcome.logInToContinue] means the account exists but the
  /// user should log in.
  Future<RegistrationOutcome> registerAccount({
    required String name,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    if (password != passwordConfirm) {
      throw ApiException(l10n.passwordsDoNotMatch2, statusCode: 400);
    }

    final normalized = email.trim().toLowerCase();
    final profile = <String, dynamic>{'name': name.trim(), 'adult_confirmed': true};

    _isLoading = true;
    _errorMessage = null;
    _sessionChanging = true;
    notifyListeners();

    try {
      final SignUpResult result;
      try {
        result = await _auth.registerWithEmailAndPassword(
          email: normalized,
          password: password,
          data: profile,
        );
      } on AuthServiceException catch (e) {
        if (e.code == 'email-already-in-use') {
          throw ApiException(e.message, statusCode: 409, data: const {'error_code': 'EMAIL_ALREADY_REGISTERED'});
        }
        if (e.code == 'network-request-failed') throw NetworkException(e.message);
        throw ApiException(e.message, statusCode: e.code == 'too-many-requests' ? 429 : 400);
      }

      if (result.alreadyRegistered) {
        throw ApiException(
          l10n.anAccountWithThisEmailAlready,
          statusCode: 409,
          data: const {'error_code': 'EMAIL_ALREADY_REGISTERED'},
        );
      }

      if (!result.hasSession) {
        _pendingEmail = normalized;
        _pendingPassword = password;
        _verificationEmailSent = true;
        return RegistrationOutcome.verifyEmail;
      }
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _sessionChanging = false;
      _isLoading = false;
      notifyListeners();
    }

    try {
      await _startSession(() => _exchange(profile: profile));
      return RegistrationOutcome.signedIn;
    } on ApiException catch (e) {
      // e.g. the birth date was refused: say so, and start clean.
      await _signOutSupabase();
      if (e is NetworkException || (e.statusCode ?? 0) >= 500) {
        return RegistrationOutcome.logInToContinue;
      }
      rethrow;
    } catch (e) {
      debugPrint('[AuthProvider] Sign-in after registration failed: ${e.runtimeType}');
      await _signOutSupabase();
      return RegistrationOutcome.logInToContinue;
    }
  }

  /// Emails a link that opens "set a new password". Completes normally
  /// whether or not [email] has an account, so it does not reveal who is
  /// registered.
  Future<void> sendPasswordResetEmail(String email) =>
      _asApiErrors(() => _auth.sendPasswordResetEmail(email: email));

  /// Sets the new password after the reset link signed this device in, then
  /// continues into the app when the account exists.
  Future<void> setNewPassword(String newPassword) async {
    try {
      await _auth.updatePassword(newPassword);
    } on AuthServiceException catch (e) {
      throw _securityError(e);
    }
    _recoveringPassword = false;
    if (!_isLoggedIn) {
      try {
        await _startSession(() => _exchange());
      } catch (e) {
        debugPrint('[AuthProvider] Sign-in after password reset skipped: ${e.runtimeType}');
      }
    }
    notifyListeners();
  }

  /// Leaves "set a new password" without changing it.
  void cancelPasswordRecovery() {
    _recoveringPassword = false;
    notifyListeners();
  }

  Future<T> _asApiErrors<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthServiceException catch (e) {
      if (e.code == 'network-request-failed') throw NetworkException(e.message);
      throw ApiException(e.message, statusCode: e.code == 'too-many-requests' ? 429 : null);
    }
  }

  /// Re-reads the plan, registers this device for push and fetches the
  /// notifications for the signed-in account. Waits while the account must
  /// choose its own password: the server refuses all of it until then
  /// ([chooseOwnPassword] runs it afterwards).
  void _startAccountSync(String when) {
    if (mustChangePassword) return;
    subscriptionService.syncWithBackend();
    notificationService.registerDeviceToken().catchError((e) {
      debugPrint('Failed to register device token on $when: $e');
    });
    notificationService.fetchNotifications().catchError((e) {
      debugPrint('Failed to fetch notifications on $when: $e');
      return <NotificationItem>[];
    });
  }

  // ============================================================
  // SECURITY SETTINGS
  // ============================================================
  //
  // Supabase owns the password, password reset and email confirmation; none
  // of it goes through Django, and no password is stored or logged here.

  SecurityStatus get securityStatus {
    bool authSession = false;
    bool passwordSignIn = false;
    bool googleSignIn = false;
    bool? verified;
    String? supabaseEmail;
    try {
      authSession = _auth.isSignedIn;
      if (authSession) {
        passwordSignIn = _auth.hasPasswordSignIn;
        googleSignIn = _auth.hasGoogleSignIn;
        verified = _auth.isEmailVerified;
        supabaseEmail = _auth.currentEmail;
      }
    } catch (_) {
      authSession = false;
    }
    return SecurityStatus(
      email: supabaseEmail ?? _currentUser?['email']?.toString(),
      emailVerified: verified ?? _currentUser?['is_verified'] == true,
      authSession: authSession,
      passwordSignIn: passwordSignIn,
      googleSignIn: googleSignIn,
      serverPasswordSignIn: !authSession && _currentUser?['can_change_password'] == true,
    );
  }

  /// Re-reads the account so the real status is shown.
  Future<SecurityStatus> refreshSecurityStatus() async {
    if (securityStatus.authSession) {
      try {
        await _auth.getAccessToken(forceRefresh: true);
      } on AuthServiceException catch (e) {
        if (e.code == 'network-request-failed') throw NetworkException(e.message);
      }
    }
    notifyListeners();
    return securityStatus;
  }

  /// Changes the password: proves [currentPassword], then sets
  /// [newPassword]. Supabase accounts: neither is sent to Django, stored or
  /// logged. An account whose password the server checks itself
  /// ([SecurityStatus.serverPasswordSignIn], e.g. staff) changes it there.
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final status = securityStatus;
    if (!status.passwordSignIn && status.serverPasswordSignIn) {
      await _changeServerPassword(currentPassword, newPassword);
      return;
    }
    if (!status.passwordSignIn) {
      throw ApiException(l10n.passwordChangeIsNotAvailableFor);
    }
    try {
      await _auth.reauthenticateWithPassword(currentPassword);
    } on AuthServiceException catch (e) {
      throw _securityError(e, wrongPassword: l10n.theCurrentPasswordIsIncorrect);
    }
    try {
      await _auth.updatePassword(newPassword);
    } on AuthServiceException catch (e) {
      throw _securityError(e);
    }
  }

  /// Adds a password to an account that signs in with Google, so the same
  /// account also logs in with its email. The Google sign-in on this device
  /// proves who it is; Supabase keeps the password, never Django.
  Future<void> setPassword(String newPassword) async {
    final status = securityStatus;
    if (!status.authSession || status.passwordSignIn) {
      throw ApiException(l10n.passwordChangeIsNotAvailableFor);
    }
    try {
      await _auth.updatePassword(newPassword);
    } on AuthServiceException catch (e) {
      throw _securityError(e);
    }
    notifyListeners();
  }

  /// "Choose your own password" after signing in with a temporary one:
  /// [temporaryPassword] proves it is the same person, [newPassword] becomes
  /// the password, and the app continues as after any sign-in.
  Future<void> chooseOwnPassword({required String temporaryPassword, required String newPassword}) async {
    await _changeServerPassword(temporaryPassword, newPassword);
    _currentUser = {...?_currentUser, 'must_change_password': false};
    try {
      final profile = await apiService.get('/api/users/me/');
      if (profile is Map<String, dynamic>) _updateUserData(profile);
    } catch (e) {
      debugPrint('[AuthProvider] Profile refresh after password change failed: ${e.runtimeType}');
    }
    if (_currentUser != null) await apiService.saveUser(_currentUser!);
    notifyListeners();
    _startAccountSync('password change');
  }

  /// `POST /api/auth/password/change/`. The server's refusals become the
  /// same readable messages as the Supabase path.
  Future<void> _changeServerPassword(String currentPassword, String newPassword) async {
    try {
      await apiService.changePassword(currentPassword: currentPassword, newPassword: newPassword);
    } on NetworkException {
      rethrow;
    } on ApiException catch (e) {
      final data = e.data;
      if (e.statusCode == 400 && data is Map) {
        if (data.containsKey('current_password')) {
          throw ApiException(l10n.theCurrentPasswordIsIncorrect, statusCode: 400, data: data);
        }
        if (data.containsKey('new_password_confirm')) {
          throw ApiException(l10n.passwordsDoNotMatch2, statusCode: 400, data: data);
        }
        final rules = data['new_password'];
        if (rules != null) {
          final first = rules is List && rules.isNotEmpty ? rules.first.toString() : rules.toString();
          throw ApiException(first.isNotEmpty ? first : l10n.thisPasswordIsTooWeakPlease, statusCode: 400, data: data);
        }
      }
      rethrow;
    }
  }

  /// What deleting the account would need right now; see
  /// [ApiService.accountDeletionStatus].
  Future<Map<String, dynamic>> accountDeletionStatus() => apiService.accountDeletionStatus();

  /// Permanently deletes the account after proving the user knows
  /// [password]: Supabase signs in again (the backend only accepts a token
  /// from a sign-in in the last few minutes), or, for an older account only
  /// in Django, the backend checks the password itself. A Google-only
  /// account uses its current sign-in. Then the session on this device is
  /// cleared like [logout].
  Future<void> deleteAccount({required String password}) async {
    final status = await apiService.accountDeletionStatus();
    if (status['can_delete'] != true) {
      throw ApiException(
        status['reason']?.toString() ?? l10n.yourAccountCannotBeDeletedRight,
        statusCode: 409,
        data: status,
      );
    }

    if (status['requires'] == 'password') {
      await apiService.deleteAccount(password: password);
    } else {
      final googleOnly = _auth.isSignedIn && !_auth.hasPasswordSignIn && _auth.hasGoogleSignIn;
      if (!googleOnly) {
        try {
          if (_auth.isSignedIn) {
            await _auth.reauthenticateWithPassword(password);
          } else {
            final email = _currentUser?['email']?.toString() ?? '';
            await _auth.loginWithEmailAndPassword(email: email, password: password);
          }
        } on AuthServiceException catch (e) {
          throw _securityError(e, wrongPassword: l10n.thatPasswordIsNotCorrect);
        }
      }
      final String? token;
      try {
        token = await _auth.getAccessToken();
      } on AuthServiceException catch (e) {
        throw _securityError(e);
      }
      if (token == null) {
        throw ApiException(l10n.couldNotConfirmYourPasswordPlease);
      }
      await apiService.deleteAccount(accessToken: token);
    }

    // The server already removed the account and its device tokens; only
    // this device's session is left to clear.
    await apiService.clearTokens();
    await logout();
  }

  static ApiException _securityError(AuthServiceException e, {String? wrongPassword}) {
    switch (e.code) {
      case 'invalid-credential':
        return ApiException(wrongPassword ?? e.message, statusCode: 400);
      case 'weak-password':
        return ApiException(l10n.thisPasswordIsTooWeakPlease, statusCode: 400);
      case 'same-password':
        return ApiException(e.message, statusCode: 400);
      case 'session-expired':
      case 'no-current-user':
        return ApiException(l10n.yourSessionHasExpiredPleaseLog3, statusCode: 401);
      case 'user-disabled':
        return ApiException(l10n.thisAccountHasBeenDisabledPlease, statusCode: 403);
      case 'too-many-requests':
        return ApiException(l10n.tooManyAttemptsPleaseWaitA2, statusCode: 429);
      case 'network-request-failed':
        return NetworkException(l10n.unableToConnectPleaseCheckYour2);
      default:
        return ApiException(e.message);
    }
  }

  // ============================================================
  // SELLER REGISTRATION ON EXISTING ACCOUNT
  // ============================================================

  /// Submits seller registration for the existing authenticated user.
  /// Activates seller capabilities and automatically sets mode to 'seller'.
  Future<void> registerSeller({
    required Map<String, String> fields,
    String? filePath,
    // The picked file's real name: on Flutter Web [filePath] is a blob: URL
    // with no extension, and the backend checks the extension.
    String? fileName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiService.multipartRequest(
        method: 'POST',
        endpoint: '/api/seller/apply/',
        fields: fields,
        fileField: filePath != null && filePath.isNotEmpty ? 'verification_document' : null,
        filePath: filePath,
        fileName: fileName,
      );

      if (response is Map<String, dynamic>) {
        final sellerData = response['seller'] as Map<String, dynamic>?;
        final updatedUserData = response['user'] as Map<String, dynamic>?;

        if (updatedUserData != null) {
          _updateUserData(updatedUserData);
        } else if (_currentUser != null) {
          _currentUser!['has_seller_profile'] = true;
          _currentUser!['seller_status'] = 'PENDING';
          _currentUser!['is_seller'] = false;
        }

        if (sellerData != null) {
          _sellerProfile = sellerData;
          _sellerStatus = sellerData['status']?.toString().toUpperCase() ?? 'PENDING';
        } else {
          _sellerStatus = 'PENDING';
        }

        // Application is PENDING admin verification.
        // User cannot switch to Seller Mode yet and remains in Buyer Mode.
        _isSeller = false;
        _currentMode = 'buyer';

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyCurrentMode, 'buyer');
        await prefs.setBool('seller_application_submitted', true);
        await prefs.setString('seller_application_status', _sellerStatus);

        if (_currentUser != null) {
          await apiService.saveUser(_currentUser!);
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // ACCOUNT SWITCHING (BUYER <-> SELLER)
  // ============================================================

  /// Switches mode between 'buyer' and 'seller' without logging out.
  /// Persists the selected mode for future app launches.
  Future<bool> switchMode(String targetMode) async {
    final mode = targetMode.toLowerCase().trim();

    if (mode == _currentMode) {
      return true;
    }

    if (mode == 'seller') {
      if (_sellerStatus == 'PENDING') {
        _errorMessage =
            l10n.yourSellerApplicationIsPendingVerification;
        debugPrint(_errorMessage);
        notifyListeners();
        return false;
      }

      if (!_isSeller && _sellerStatus != 'APPROVED') {
        _errorMessage =
            l10n.youMustHaveAVerifiedSeller;
        debugPrint(_errorMessage);
        notifyListeners();
        return false;
      }
    }

    _currentMode = mode;
    _errorMessage = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyCurrentMode, _currentMode);
    } catch (e) {
      debugPrint('Error saving current mode: $e');
    }

    // Refresh notifications to reflect the mode switch if applicable
    notificationService.fetchNotifications().catchError((_) => <NotificationItem>[]);

    notifyListeners();
    return true;
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  /// Clears stored tokens, local session data, and resets state.
  ///
  /// Order: 1. FCM device token unregistered while the Django token still
  /// works; 2. Supabase sign-out; 3-4. Django access and refresh tokens (and
  /// the cached user) cleared; 5. local state reset. The caller then returns
  /// to the login screen.
  Future<void> logout() async {
    _isLoading = true;
    _sessionChanging = true;
    notifyListeners();

    // Never keep sending a meet-up location for an account that signed out.
    meetupLiveSharing.stopAll();

    try {
      // Unregister FCM device token before logging out to prevent push leakage
      await notificationService.unregisterDeviceToken().catchError((e) {
        debugPrint('Error unregistering device token on logout: $e');
      });
      // After the FCM unregister above, which still needs the Django token.
      await _signOutSupabase();
      await apiService.logout();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyCurrentMode);
      await prefs.remove('seller_application_submitted');
      await prefs.remove('seller_application_status');
    } catch (e) {
      debugPrint('Error during logout: $e');
    } finally {
      _sessionChanging = false;
      _currentUser = null;
      _isLoggedIn = false;
      _isSeller = false;
      _sellerStatus = 'NONE';
      _sellerProfile = null;
      _currentMode = 'buyer';
      _isLoading = false;
      _errorMessage = null;
      subscriptionService.reset();
      buyerSubscriptionService.reset();
      // Account-specific data held by app-wide singletons: the next account
      // to sign in on this device must start from nothing, not from ours.
      cartService.resetForSignOut();
      notificationService.resetForSignOut();
      orderService.clearOrders();
      productService.resetForSignOut();
      notifyListeners();
    }
  }

  // ============================================================
  // HELPER: UPDATE STATE FROM USER DATA MAP
  // ============================================================

  void _updateUserData(Map<String, dynamic> data) {
    _currentUser = Map<String, dynamic>.from(data);

    // Extract seller capabilities
    final bool isSellerFlag = data['is_seller'] == true;
    final String status = (data['seller_status'] ?? '').toString().toUpperCase();

    _sellerStatus = status.isNotEmpty ? status : (isSellerFlag ? 'APPROVED' : 'NONE');
    // An account is strictly an approved seller only when status is APPROVED
    _isSeller = _sellerStatus == 'APPROVED' || (isSellerFlag && _sellerStatus != 'PENDING' && _sellerStatus != 'REJECTED');

    if (data['seller_profile'] is Map<String, dynamic>) {
      _sellerProfile = data['seller_profile'] as Map<String, dynamic>;
      if (_sellerProfile!['status'] != null) {
        _sellerStatus = _sellerProfile!['status'].toString().toUpperCase();
        _isSeller = _sellerStatus == 'APPROVED';
      }
    }
  }

  /// Seeds the provider from a user payload without hitting the API, so widget
  /// tests can render buyer/seller screens with realistic (and deliberately
  /// long) profile data. Not used by the app itself.
  @visibleForTesting
  void debugSeedUserData(Map<String, dynamic> data, {String mode = 'buyer'}) {
    _updateUserData(data);
    _isLoggedIn = true;
    _currentMode = mode;
    _isInitialized = true;
    notifyListeners();
  }
}

final AuthProvider authProvider = AuthProvider();
