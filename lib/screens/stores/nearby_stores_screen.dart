import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:geolocator/geolocator.dart';

import '../../models/geo_point.dart';
import '../../models/nearby_store.dart';
import '../../services/api_service.dart';
import '../../services/directions_service.dart';
import '../../services/location_service.dart';
import '../../services/map_service.dart';
import '../../services/store_service.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/map/location_picker_map.dart';
import '../../widgets/responsive_layout.dart';
import '../product/seller_shop_screen.dart';
import '../../theme/app_colors.dart';
import '../../widgets/skeleton/skeleton_layouts.dart';
import '../../widgets/motion.dart';

import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/localization/l10n.dart';
import '../../widgets/app_back_button.dart';
// BagsakAni palette — the same greens, surfaces and text colours as the Home
// screen, so the Map reads as part of the app rather than a separate theme.

/// Loads the stores for the buyer map. [origin] is the buyer's real position,
/// or null when it is unknown.
typedef NearbyStoreLoader = Future<NearbyStoresResult> Function({
  GeoPoint? origin,
  required String search,
});

/// Resolves the buyer's real device position. With [allowPrompt] false it
/// must not show the system permission dialog.
typedef BuyerLocator = Future<GeoPoint> Function({required bool allowPrompt});

/// Opens turn-by-turn navigation from [origin] (the buyer) to [destination]
/// (the store). Returns false when nothing could handle it.
typedef DirectionsLauncher = Future<bool> Function({
  GeoPoint? origin,
  required GeoPoint destination,
});

/// Buyer store discovery — the "Map" tab.
///
/// A full-screen map of BagsakAni stores with a search bar and filter
/// chips on top, floating map controls, and a preview card for the tapped
/// store. The same stores also render as a List View.
///
/// Two locations appear here and are never mixed:
///  * the BUYER's position — their live GPS fix, used only to centre the map,
///    measure distance and sort; it is never sent anywhere as a store; and
///  * each SELLER's saved store location — the pins, from
///    `/api/sellers/nearby/`, which excludes the viewer's own store.
///
/// Location is requested when the screen opens (the permission dialog at most
/// once per app session) and again only when the buyer taps My Location. The
/// buyer is never tracked continuously, and if they decline, the map stays
/// fully browsable without distances.
class NearbyStoresScreen extends StatefulWidget {
  /// True when shown as a tab of the buyer's bottom navigation, where there is
  /// nothing to go back to.
  final bool embedded;

  @visibleForTesting
  final NearbyStoreLoader? storeLoader;

  @visibleForTesting
  final BuyerLocator? buyerLocator;

  @visibleForTesting
  final DirectionsLauncher? directionsLauncher;

  const NearbyStoresScreen({
    super.key,
    this.embedded = false,
    this.storeLoader,
    this.buyerLocator,
    this.directionsLauncher,
  });

  /// Clears the per-session location memory (for tests).
  @visibleForTesting
  static void resetSessionState() => _NearbyStoresScreenState._resetSession();

  @override
  State<NearbyStoresScreen> createState() => _NearbyStoresScreenState();
}

class _NearbyStoresScreenState extends State<NearbyStoresScreen> {
  /// The whole marketplace fits comfortably under this, so the map and the
  /// list can filter locally without another request per chip.
  static const int _storeLimit = 300;

  /// A real GPS fix this recent is reused when the Map tab is reopened, so
  /// switching tabs does not re-run location every time.
  static const Duration _fixReuseWindow = Duration(minutes: 5);

  // Per app session: the system permission dialog is shown automatically at
  // most once; after that only an explicit "My Location" tap may ask again.
  static bool _autoPromptUsed = false;
  static GeoPoint? _sessionFix;
  static DateTime? _sessionFixAt;

  static void _resetSession() {
    _autoPromptUsed = false;
    _sessionFix = null;
    _sessionFixAt = null;
  }

  final GlobalKey<LocationPickerMapState> _mapKey =
      GlobalKey<LocationPickerMapState>();
  final TextEditingController _searchController = TextEditingController();

  GeoPoint? _buyerLocation;
  List<NearbyStore> _stores = [];
  int? _selectedStoreId;

  /// Which way the preview card last changed: 1 = next (swiped left),
  /// -1 = previous (swiped right), 0 = picked on the map (fade only).
  int _cardDirection = 0;

  /// How far the preview card is being dragged sideways, in pixels.
  double _cardDragDx = 0;
  bool _cardDragging = false;

  bool _isListView = false;
  bool _nearbyOnly = false;
  String? _category;

  /// Every category seen among eligible stores, keyed case-insensitively. A
  /// search only ever adds to it, so chips do not vanish while searching.
  final Map<String, String> _categoryUniverse = {};

  bool _isLoadingStores = true;
  bool _isLocating = false;
  bool _hasLoadedOnce = false;
  bool _hasFramedMap = false;

  /// Why the buyer's location is unavailable, with the action that fixes it.
  _LocationIssue? _locationIssue;

  /// A store-API failure, shown with a Try Again action.
  String? _storeError;

  /// In-app route, drawn only when external navigation could not be opened.
  InAppRoute? _route;
  int? _routeStoreId;
  int? _directionsStoreId;

  double _previewHeight = 0;

  Timer? _searchDebounce;

  /// Guards against a slow response overwriting a newer one.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();

    final fixAt = _sessionFixAt;
    if (_sessionFix != null &&
        fixAt != null &&
        DateTime.now().difference(fixAt) < _fixReuseWindow) {
      // A genuine fix taken minutes ago in this session — not a guess.
      _buyerLocation = _sessionFix;
    }

    // Stores load straight away; a fresh GPS fix (which may wait on the
    // permission dialog) fills in distances when it arrives.
    _loadStores();
    final allowPrompt = !_autoPromptUsed;
    _autoPromptUsed = true;
    _resolveBuyerLocation(userInitiated: false, allowPrompt: allowPrompt);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // LOCATION
  // ---------------------------------------------------------------------------

  Future<GeoPoint> _locate({required bool allowPrompt}) {
    final locator = widget.buyerLocator;
    if (locator != null) return locator(allowPrompt: allowPrompt);
    return locationService.getCurrentPoint(allowPrompt: allowPrompt);
  }

  Future<void> _resolveBuyerLocation({
    required bool userInitiated,
    bool allowPrompt = true,
  }) async {
    if (_isLocating) return;
    setState(() => _isLocating = true);

    try {
      final point = await _locate(allowPrompt: allowPrompt);
      if (!mounted) return;
      _sessionFix = point;
      _sessionFixAt = DateTime.now();
      setState(() {
        _buyerLocation = point;
        _locationIssue = null;
        _stores = _withDistances(_stores, point);
      });

      if (userInitiated || !_hasFramedMap) {
        _mapKey.currentState?.moveTo(point, zoom: 15);
        _hasFramedMap = true;
      }
    } on LocationUnavailableException catch (e) {
      if (!mounted) return;
      setState(() => _locationIssue = _LocationIssue.fromState(e.state));
      if (!_hasFramedMap) _frameStores();
    } catch (_) {
      if (!mounted) return;
      setState(() => _locationIssue =
          _LocationIssue.fromState(LocationPermissionState.unavailable));
      if (!_hasFramedMap) _frameStores();
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// Distances measured from the buyer's real position, nearest first.
  List<NearbyStore> _withDistances(List<NearbyStore> stores, GeoPoint origin) {
    return stores.map((s) => s.withDistanceFrom(origin)).toList()
      ..sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
  }

  Future<void> _fixLocationIssue() async {
    final issue = _locationIssue;
    if (issue == null) return;
    try {
      switch (issue.state) {
        case LocationPermissionState.deniedForever:
          await Geolocator.openAppSettings();
          return;
        case LocationPermissionState.serviceDisabled:
          await Geolocator.openLocationSettings();
          return;
        default:
          break;
      }
    } catch (_) {
      // Settings shortcuts are unavailable on some platforms (web); asking
      // again below is still a sensible next step.
    }
    await _resolveBuyerLocation(userInitiated: true);
  }

  // ---------------------------------------------------------------------------
  // STORES
  // ---------------------------------------------------------------------------

  Future<NearbyStoresResult> _fetch() {
    final loader = widget.storeLoader;
    final search = _searchController.text;
    if (loader != null) {
      return loader(origin: _buyerLocation, search: search);
    }
    return storeService.fetchNearbyStores(
      origin: _buyerLocation,
      radiusKm: null,
      search: search,
      limit: _storeLimit,
    );
  }

  Future<void> _loadStores() async {
    final requestId = ++_requestId;
    setState(() {
      _isLoadingStores = true;
      _storeError = null;
    });

    try {
      final result = await _fetch();
      if (!mounted || requestId != _requestId) return;

      final origin = _buyerLocation;
      final stores = origin != null && !result.hasBuyerLocation
          // The location arrived after the request left: measure locally.
          ? _withDistances(result.stores, origin)
          : result.stores;

      setState(() {
        _stores = stores;
        _isLoadingStores = false;
        _hasLoadedOnce = true;
        _rememberCategories(stores);
        if (_selectedStoreId != null &&
            !stores.any((s) => s.id == _selectedStoreId)) {
          _selectedStoreId = null;
        }
      });

      // Without a GPS fix, show the buyer where the stores are.
      if (!_hasFramedMap && _buyerLocation == null && !_isLocating) {
        _frameStores();
      }
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoadingStores = false;
        _hasLoadedOnce = true;
        _storeError = _friendlyError(e);
      });
    }
  }

  void _rememberCategories(List<NearbyStore> stores) {
    // An unfiltered load is the full picture of eligible stores; a search
    // result only adds, so chips never disappear mid-search.
    if (_searchController.text.trim().isEmpty) _categoryUniverse.clear();
    for (final store in stores) {
      for (final name in store.allCategories) {
        _categoryUniverse.putIfAbsent(name.toLowerCase(), () => name);
      }
    }
  }

  void _frameStores() {
    final points = _visibleStores.map((s) => s.point).toList();
    if (points.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _mapKey.currentState?.fitPoints(
        points,
        padding: const EdgeInsets.fromLTRB(60, 150, 60, 80),
        maxZoom: 15,
      );
    });
    _hasFramedMap = true;
  }

  String _friendlyError(Object error) {
    if (error is UnauthorizedException) {
      return l10n.yourSessionExpiredPleaseLogIn2;
    }
    if (error is NetworkException) {
      // Say which: no internet, or our server busy/starting.
      return error.message.isNotEmpty ? error.message : l10n.noConnectionToTheServerCheck;
    }
    if (error is ApiException) {
      if (error.statusCode == 500) {
        return l10n.somethingWentWrongOnOurSide;
      }
      return error.message;
    }
    return l10n.couldNotLoadStoresPleaseTry;
  }

  void _onSearchChanged(String _) {
    setState(() {}); // Shows / hides the clear button.
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), _loadStores);
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _loadStores();
  }

  // ---------------------------------------------------------------------------
  // FILTERS
  // ---------------------------------------------------------------------------

  /// The stores the map and the list both show right now.
  List<NearbyStore> get _visibleStores {
    return _stores.where((store) {
      if (_nearbyOnly && !store.isNearby) return false;
      if (_category != null && !store.matchesCategory(_category!)) return false;
      return true;
    }).toList();
  }

  int get _nearbyCount => _stores.where((s) => s.isNearby).length;

  /// Categories that exist among eligible stores. The selected one always
  /// stays visible so it can be switched off.
  List<String> get _availableCategories {
    final byKey = Map<String, String>.of(_categoryUniverse);
    final selected = _category;
    if (selected != null) byKey.putIfAbsent(selected.toLowerCase(), () => selected);
    return byKey.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  NearbyStore? get _selectedStore {
    final id = _selectedStoreId;
    if (id == null) return null;
    for (final store in _visibleStores) {
      if (store.id == id) return store;
    }
    return null;
  }

  Future<void> _toggleNearby() async {
    if (_nearbyOnly) {
      setState(() => _nearbyOnly = false);
      return;
    }
    setState(() {
      _nearbyOnly = true;
      _selectedStoreId = null;
    });
    if (_buyerLocation == null) {
      await _resolveBuyerLocation(userInitiated: true);
    } else {
      _mapKey.currentState?.moveTo(_buyerLocation!, zoom: 13);
    }
  }

  void _showAllStores() {
    setState(() {
      _nearbyOnly = false;
      _category = null;
    });
  }

  void _selectCategory(String name) {
    setState(() {
      _category = _category == name ? null : name;
      if (_selectedStore == null) _selectedStoreId = null;
    });
  }

  void _toggleView() {
    FocusScope.of(context).unfocus();
    setState(() => _isListView = !_isListView);
  }

  // ---------------------------------------------------------------------------
  // STORE ACTIONS
  // ---------------------------------------------------------------------------

  void _onMarkerTapped(MapMarkerData marker) {
    final store = marker.payload;
    if (store is NearbyStore) _selectStore(store);
  }

  void _selectStore(
    NearbyStore store, {
    bool moveMap = true,
    int direction = 0,
  }) {
    setState(() {
      _selectedStoreId = store.id;
      _cardDirection = direction;
    });
    if (moveMap) _mapKey.currentState?.moveTo(store.point);
  }

  void _stepSelection(int delta) {
    final stores = _visibleStores;
    if (stores.length < 2) return;
    final index = stores.indexWhere((s) => s.id == _selectedStoreId);
    if (index < 0) return;
    final next = stores[(index + delta + stores.length) % stores.length];
    _selectStore(next, direction: delta);
  }

  // The preview card follows the finger while dragged. On release, a quick
  // flick or a long enough drag moves to the next/previous store; anything
  // less eases the card back into place.
  void _onCardDragUpdate(DragUpdateDetails details, int storeCount) {
    // With nowhere to go, the card resists instead of hitting a wall.
    final friction = storeCount > 1 ? 1.0 : 0.25;
    setState(() {
      _cardDragging = true;
      _cardDragDx += details.delta.dx * friction;
    });
  }

  void _onCardDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final dx = _cardDragDx;
    setState(() {
      _cardDragging = false;
      _cardDragDx = 0;
    });
    if (velocity.abs() >= 250) {
      _stepSelection(velocity < 0 ? 1 : -1);
    } else if (dx.abs() >= 72) {
      _stepSelection(dx < 0 ? 1 : -1);
    }
  }

  void _clearSelection() {
    if (_selectedStoreId == null) return;
    setState(() => _selectedStoreId = null);
  }

  /// Opens the shop page the rest of the app already uses — the same seller,
  /// product and review data, never a separate store copy.
  void _openStore(NearbyStore store) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SellerShopScreen(
          sellerId: store.id,
          sellerName: store.storeName,
          sellerLocation: store.address,
          sellerRating: store.rating,
          sellerImage: store.imageUrl ?? '',
        ),
      ),
    );
  }

  Future<bool> _launchDirections(GeoPoint? origin, GeoPoint destination) {
    final launcher = widget.directionsLauncher;
    if (launcher != null) {
      return launcher(origin: origin, destination: destination);
    }
    return directionsService.openExternalNavigation(
      origin: origin,
      destination: destination,
    );
  }

  /// Turn-by-turn navigation FROM the buyer's real position TO the seller's
  /// saved store coordinates, falling back to a route drawn on this map when
  /// no navigation app can be opened.
  Future<void> _openDirections(NearbyStore store) async {
    if (_directionsStoreId != null) return;
    setState(() => _directionsStoreId = store.id);

    try {
      final opened = await _launchDirections(_buyerLocation, store.point);
      if (opened || !mounted) return;

      if (_buyerLocation == null) {
        await _resolveBuyerLocation(userInitiated: false);
      }
      final origin = _buyerLocation;
      if (!mounted) return;
      if (origin == null) {
        _showMessage(
          l10n.turnOnLocationSoWeCan(store.storeName),
        );
        return;
      }

      final route = await directionsService.fetchRoute(
        origin: origin,
        destination: store.point,
      );
      if (!mounted) return;

      setState(() {
        _route = route;
        _routeStoreId = store.id;
        _selectedStoreId = store.id;
        _isListView = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapKey.currentState?.fitPoints(
          route.points,
          padding: EdgeInsets.fromLTRB(56, 170, 56, _previewHeight + 48),
          maxZoom: 16,
        );
      });
      _showMessage(
        route.isApproximate
            ? l10n.navigationAppUnavailableShowingAStraight
            : l10n.navigationAppUnavailableShowingTheRoute,
      );
    } finally {
      if (mounted) setState(() => _directionsStoreId = null);
    }
  }

  void _clearRoute() {
    setState(() {
      _route = null;
      _routeStoreId = null;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideAppSnackBar()
      ..showAppSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final visible = _visibleStores;
    final selected = _selectedStore;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Stack(
          children: [
            // The map stays alive behind the list, so switching views keeps
            // the camera where the buyer left it.
            Positioned.fill(
              child: Offstage(
                offstage: _isListView,
                child: TickerMode(
                  enabled: !_isListView,
                  child: _buildMap(visible, selected),
                ),
              ),
            ),
            Column(
              children: [
                _buildTopBar(overMap: !_isListView),
                Expanded(
                  child: _isListView
                      ? _buildListView(visible)
                      : _buildMapOverlay(visible, selected),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(List<NearbyStore> visible, NearbyStore? selected) {
    final routeVisible = _route != null && _routeStoreId == selected?.id;

    return LocationPickerMap(
      key: _mapKey,
      initialLocation: _buyerLocation,
      currentLocation: _buyerLocation,
      showCurrentLocation: true,
      markers: [
        for (final store in visible)
          MapMarkerData(
            id: '${store.id}',
            point: store.point,
            label: store.storeName,
            badge: store.isOwnStore
                ? l10n.yourStore
                : (store.isNearby ? l10n.nearby : ''),
            imageUrl: store.imageUrl,
            style: MapMarkerStyle.avatar,
            isSelected: store.id == selected?.id,
            payload: store,
          ),
      ],
      onMarkerTap: _onMarkerTapped,
      onMapTap: (_) => _clearSelection(),
      routePoints: routeVisible ? _route!.points : const [],
      routeIsApproximate: _route?.isApproximate ?? false,
      // Browsing only: this map never picks a location, and the screen draws
      // its own floating controls.
      allowLocationSelection: false,
      showDeliveryMarker: false,
      allowCurrentLocation: false,
      showZoomControls: false,
      initialZoom: MapProviderConfig.areaZoom,
      bottomInset: selected == null ? 0 : _previewHeight + 12,
    );
  }

  // TOP BAR ------------------------------------------------------------------

  Widget _buildTopBar({required bool overMap}) {
    final isWide =
        MediaQuery.sizeOf(context).width >= ResponsiveBreakpoints.mobileMax;
    final canGoBack = !widget.embedded && Navigator.canPop(context);

    final constrained = Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isWide ? 620 : double.infinity),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.md, AppSpace.md, 0),
              child: _buildSearchBar(canGoBack: canGoBack),
            ),
            const SizedBox(height: AppSpace.md),
            _buildFilterChips(),
            if (_locationIssue != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.sm, AppSpace.md, 0),
                child: _buildLocationNotice(_locationIssue!),
              ),
            const SizedBox(height: AppSpace.sm),
          ],
        ),
      ),
    );

    // Over the map the controls float; above the list they sit on a white
    // header, like the top of the Home screen.
    if (overMap) return constrained;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: constrained,
    );
  }

  Widget _buildSearchBar({required bool canGoBack}) {
    return Material(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.shadow.withValues(alpha: 0.26),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            if (canGoBack)
              const AppBackButton(),
            Padding(
              padding: EdgeInsets.only(left: canGoBack ? 0 : AppSpace.lg, right: AppSpace.sm),
              child: Icon(
                Icons.search_rounded,
                color: AppColors.primaryGreen,
                size: 26,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: (_) {
                  _searchDebounce?.cancel();
                  _loadStores();
                },
                textInputAction: TextInputAction.search,
                cursorColor: AppColors.primaryGreen,
                style: context.text.bodyLarge,
                decoration: InputDecoration(
                  hintText: l10n.searchStoresNearYou,
                  hintStyle: TextStyle(fontSize: AppTextSize.body, color: AppColors.secondaryText),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: AppSpace.lg),
                ),
              ),
            ),
            if (_isLoadingStores && _hasLoadedOnce)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpace.sm),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            if (_searchController.text.isNotEmpty)
              IconButton(
                tooltip: l10n.clearSearch,
                onPressed: _clearSearch,
                icon: Icon(
                  Icons.close_rounded,
                  size: 24,
                  color: AppColors.primaryText,
                ),
              ),
            // List / Map switching lives in the chip row with a label, so it
            // is not repeated here as an unlabeled icon.
            const SizedBox(width: AppSpace.sm),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final allSelected = !_nearbyOnly && _category == null;
    // A count only once stores have loaded, never "0 stores nearby" mid-load.
    final nearbyLabel = _buyerLocation == null || !_hasLoadedOnce
        ? l10n.nearby
        : l10n.text2(_nearbyCount);

    final chips = <Widget>[
      // First, so the Map / List switch is on screen even on a 360dp phone
      // instead of scrolled off behind the filters.
      _FilterChipButton(
        icon: _isListView ? Icons.map_outlined : Icons.view_list_rounded,
        label: _isListView ? l10n.mapView : l10n.listView,
        selected: false,
        onTap: _toggleView,
      ),
      _FilterChipButton(
        icon: Icons.near_me_rounded,
        label: nearbyLabel,
        selected: _nearbyOnly,
        busy: _isLocating && _nearbyOnly,
        onTap: _toggleNearby,
      ),
      _FilterChipButton(
        icon: Icons.storefront_rounded,
        label: l10n.allStores,
        selected: allSelected,
        onTap: _showAllStores,
      ),
      for (final name in _availableCategories)
        _FilterChipButton(
          icon: _categoryIcon(name),
          label: name,
          selected: _category == name,
          onTap: () => _selectCategory(name),
        ),
    ];

    return SizedBox(
      height: context.scaledByText(56),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        clipBehavior: Clip.none,
        itemCount: chips.length,
        separatorBuilder: (context, index) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (context, index) => Center(child: chips[index]),
      ),
    );
  }

  static IconData _categoryIcon(String name) {
    final key = name.toLowerCase();
    if (key.contains('vegetable')) return Icons.eco_rounded;
    if (key.contains('fruit')) return Icons.local_florist_rounded;
    if (key.contains('fish') || key.contains('seafood')) {
      return Icons.set_meal_rounded;
    }
    if (key.contains('meat') || key.contains('poultry') || key.contains('pork')) {
      return Icons.kebab_dining_rounded;
    }
    if (key.contains('rice') || key.contains('grain') || key.contains('corn')) {
      return Icons.grass_rounded;
    }
    if (key.contains('root')) return Icons.spa_rounded;
    if (key.contains('herb') || key.contains('spice')) {
      return Icons.local_florist_outlined;
    }
    if (key.contains('egg') || key.contains('dairy')) return Icons.egg_rounded;
    if (key.contains('sari') || key.contains('retail')) {
      return Icons.local_convenience_store_rounded;
    }
    if (key.contains('farm')) return Icons.agriculture_rounded;
    return Icons.sell_outlined;
  }

  Widget _buildLocationNotice(_LocationIssue issue) {
    return Material(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.shadow.withValues(alpha: 0.26),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.md, AppSpace.xs, AppSpace.sm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.sm),
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_off_outlined,
                size: 20,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    issue.message,
                    style: TextStyle(
                      fontSize: AppTextSize.body,
                      color: AppColors.primaryText,
                      height: 1.35,
                    ),
                  ),
                  TextButton(
                    onPressed: _isLocating ? null : _fixLocationIssue,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 50),
                    ),
                    child: Text(
                      issue.actionLabel,
                      style: const TextStyle(
                        fontSize: AppTextSize.body,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.close,
              onPressed: () => setState(() => _locationIssue = null),
              icon: Icon(
                Icons.close_rounded,
                size: 24,
                color: AppColors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MAP OVERLAY --------------------------------------------------------------

  Widget _buildMapOverlay(List<NearbyStore> visible, NearbyStore? selected) {
    final width = MediaQuery.sizeOf(context).width;
    final cardMaxWidth =
        width >= ResponsiveBreakpoints.mobileMax ? 540.0 : width;

    Widget? bottom;
    if (selected != null) {
      bottom = _MeasureSize(
        onChange: (size) {
          if (mounted && (size.height - _previewHeight).abs() > 0.5) {
            setState(() => _previewHeight = size.height);
          }
        },
        // Slides up into view when a store is first selected; switching
        // between stores cross-fades inside the card.
        child: Entrance(
          offsetY: 16,
          child: _buildPreviewCard(selected, visible.length),
        ),
      );
    } else if (_storeError != null) {
      bottom = _buildMapStatusCard(
        icon: Icons.cloud_off_rounded,
        title: l10n.couldNotLoadStores,
        message: _storeError!,
        actionLabel: l10n.tryAgain,
        onAction: _loadStores,
      );
    } else if (!_isLoadingStores && visible.isEmpty) {
      bottom = _buildEmptyStatusCard(forMap: true);
    } else if (_isLoadingStores && !_hasLoadedOnce) {
      bottom = _buildLoadingPill();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.md, 0, AppSpace.md, AppSpace.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // On very short screens (small phone, notice open, keyboard up) the
          // card gets the room; the map can still be pinched and dragged.
          final showControls = constraints.maxHeight >= 300;

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showControls)
                Align(
                  alignment: Alignment.centerRight,
                  child: _buildMapControls(),
                ),
              if (bottom != null) ...[
                if (showControls) const SizedBox(height: AppSpace.md),
                // Flexible + scroll: a tall card shrinks and scrolls instead
                // of overflowing, whatever the font scale or screen height.
                Flexible(
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: cardMaxWidth),
                        child: bottom,
                      ),
                    ),
                  ),
                ),
              ] else
                // Keeps the controls clear of the map attribution.
                const SizedBox(height: AppSpace.md),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RoundMapButton(
          icon: Icons.my_location_rounded,
          tooltip: l10n.myLocation,
          busy: _isLocating,
          highlighted: _buyerLocation != null,
          onPressed: _isLocating
              ? null
              : () => _resolveBuyerLocation(userInitiated: true),
        ),
        const SizedBox(height: AppSpace.md),
        _RoundMapButton(
          icon: Icons.add_rounded,
          tooltip: l10n.zoomIn,
          onPressed: () => _mapKey.currentState?.zoomIn(),
        ),
        const SizedBox(height: AppSpace.md),
        _RoundMapButton(
          icon: Icons.remove_rounded,
          tooltip: l10n.zoomOut,
          onPressed: () => _mapKey.currentState?.zoomOut(),
        ),
      ],
    );
  }

  Widget _buildLoadingPill() {
    return Center(
      child: Material(
        color: AppColors.surface,
        elevation: 2,
        shadowColor: AppColors.shadow.withValues(alpha: 0.26),
        shape: StadiumBorder(side: BorderSide(color: AppColors.border)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryGreen,
                ),
              ),
              SizedBox(width: AppSpace.md),
              Flexible(
                child: Text(
                  l10n.findingStores,
                  style: TextStyle(
                    fontSize: AppTextSize.body,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// What to say when no store is showing, and the one action that helps.
  Widget _buildEmptyStatusCard({required bool forMap}) {
    String title;
    String message;
    String? actionLabel;
    VoidCallback? onAction;

    if (_nearbyOnly && _buyerLocation == null) {
      title = l10n.locationNeeded;
      message = l10n.turnOnLocationToSeeStores;
      actionLabel = l10n.useMyLocation;
      onAction = () => _resolveBuyerLocation(userInitiated: true);
    } else if (_stores.isEmpty && _searchController.text.trim().isNotEmpty) {
      title = l10n.noStoresFound;
      message = l10n.nothingMatches(_searchController.text.trim());
      actionLabel = l10n.clearSearch2;
      onAction = _clearSearch;
    } else if (_stores.isEmpty) {
      title = l10n.noStoresOnTheMapYet;
      message = l10n.storesShowWhenOpen;
      actionLabel = l10n.refresh;
      onAction = _loadStores;
    } else if (_nearbyOnly && _category == null) {
      title = l10n.noNearbyStores;
      message = l10n.noStoresWithinKmOfYou(NearbyStore.nearbyRadiusKm.toStringAsFixed(0));
      actionLabel = l10n.showAllStores;
      onAction = _showAllStores;
    } else {
      title = l10n.noMatchingStores;
      message = l10n.noStoresMatchTheseFilters;
      actionLabel = l10n.showAllStores;
      onAction = _showAllStores;
    }

    if (forMap) {
      return _buildMapStatusCard(
        icon: Icons.storefront_outlined,
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
      );
    }

    return _CenteredState(
      icon: Icons.storefront_outlined,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  Widget _buildMapStatusCard({
    required IconData icon,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Material(
      color: AppColors.surface,
      elevation: 3,
      shadowColor: AppColors.shadow.withValues(alpha: 0.26),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.sm),
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryGreen, size: 20),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: AppTextSize.body,
                      color: AppColors.primaryText,
                      height: 1.35,
                    ),
                  ),
                  // Under the text, never beside it, so a narrow screen can
                  // not squeeze the message into a sliver.
                  if (actionLabel != null && onAction != null)
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 50),
                      ),
                      child: Text(
                        actionLabel,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PREVIEW CARD -------------------------------------------------------------

  Widget _buildPreviewCard(NearbyStore store, int storeCount) {
    final hasRoute = _route != null && _routeStoreId == store.id;

    final reduced = AppMotion.reduced(context);

    return GestureDetector(
      // Swipe the card to move between stores, like flicking through pins.
      onHorizontalDragUpdate: (details) => _onCardDragUpdate(details, storeCount),
      onHorizontalDragEnd: _onCardDragEnd,
      child: AnimatedSwitcher(
        duration: reduced ? Duration.zero : AppMotion.medium,
        // The next store comes in from the side the finger moved away from
        // and the old one leaves the other way; a store picked on the map
        // just fades in.
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(store.id);
          final shift = 0.12 * _cardDirection * (incoming ? 1 : -1);
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppMotion.ease,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(shift, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
        child: AnimatedContainer(
          key: ValueKey(store.id),
          // Tracks the finger 1:1 while dragging; eases back when let go.
          duration: _cardDragging || reduced ? Duration.zero : AppMotion.medium,
          curve: AppMotion.ease,
          transform: Matrix4.translationValues(_cardDragDx, 0, 0),
          child: Material(
            color: AppColors.surface,
            elevation: 4,
            shadowColor: AppColors.shadow.withValues(alpha: 0.26),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: () => _openStore(store),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.sm, AppSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _storeAvatar(store, radius: 28),
                        const SizedBox(width: AppSpace.md),
                        Expanded(child: _buildStoreDetails(store, compact: false)),
                        Column(
                          children: [
                            IconButton(
                              tooltip: l10n.close,
                              onPressed: _clearSelection,
                              icon: Icon(
                                Icons.close_rounded,
                                size: 24,
                                color: AppColors.primaryText,
                              ),
                            ),
                            if (storeCount > 1)
                              IconButton(
                                tooltip: l10n.nextStore,
                                onPressed: () => _stepSelection(1),
                                icon: Icon(
                                  Icons.chevron_right_rounded,
                                  size: 28,
                                  color: AppColors.primaryText,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    if (hasRoute) ...[
                      const SizedBox(height: AppSpace.md),
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpace.sm),
                        child: _buildRouteStrip(_route!),
                      ),
                    ],
                    const SizedBox(height: AppSpace.md),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpace.sm),
                      child: _buildStoreActions(store),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteStrip(InAppRoute route) {
    final distance = formatDistanceKm(route.distanceKm);
    final text = route.isApproximate
        ? l10n.straightLineGuide(distance)
        : [distance, route.durationLabel]
            .where((part) => part.isNotEmpty)
            .join(' · ');

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.xs, AppSpace.xs, AppSpace.xs),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.route_rounded, size: 20, color: AppColors.primaryGreen),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: AppTextSize.small, color: AppColors.primaryText),
            ),
          ),
          TextButton(
            onPressed: _clearRoute,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            ),
            child: Text(
              l10n.clear,
              style: TextStyle(fontSize: AppTextSize.body, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  /// Name, distance, open status, place and categories — shared by the
  /// preview card and the list cards so both always read the same.
  Widget _buildStoreDetails(NearbyStore store, {required bool compact}) {
    final distance = store.distanceLabel;
    final status = store.openStatusLabel;
    final hours = store.openingHoursLabel;
    final place = store.locationLabel;
    final seller = store.sellerName.trim();
    final showSeller = seller.isNotEmpty &&
        seller.toLowerCase() != store.storeName.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          store.storeName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppTextSize.bodyLarge,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryText,
            height: 1.25,
          ),
        ),
        if (showSeller) ...[
          const SizedBox(height: 1),
          Text(
            l10n.by(seller),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall,
          ),
        ],
        const SizedBox(height: AppSpace.xs),
        Wrap(
          spacing: 8,
          runSpacing: 3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (distance.isNotEmpty)
              _InfoTag(
                icon: Icons.near_me_rounded,
                text: store.isNearby ? l10n.nearby2(distance) : distance,
                color: AppColors.brightAccent,
                bold: true,
              )
            else if (_buyerLocation == null)
              _InfoTag(
                icon: Icons.near_me_outlined,
                text: l10n.distanceUnavailable,
                color: AppColors.secondaryText,
              ),
            if (status.isNotEmpty)
              _InfoTag(
                icon: Icons.circle,
                iconSize: 10,
                text: status,
                color: store.isOpen! ? AppColors.brightAccent : AppColors.error,
                bold: true,
              ),
            if (store.hasRating)
              _InfoTag(
                icon: Icons.star_rounded,
                text: '${store.rating} (${store.reviewCount})',
                color: AppColors.warning,
              ),
            if (store.productCount > 0)
              _InfoTag(
                icon: Icons.inventory_2_outlined,
                text: '${store.productCount} '
                    '${store.productCount == 1 ? 'product' : 'products'}',
                color: AppColors.secondaryText,
              ),
          ],
        ),
        if (place.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            place,
            maxLines: compact ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTextSize.body,
              color: AppColors.primaryText,
              height: 1.3,
            ),
          ),
        ],
        if (hours.isNotEmpty && !compact) ...[
          const SizedBox(height: AppSpace.xxs),
          Text(
            hours,
            style: context.text.bodySmall,
          ),
        ],
        if (store.categorySummary.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            store.categorySummary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTextSize.small,
              fontWeight: FontWeight.w600,
              color: AppColors.brightAccent,
            ),
          ),
        ],
        if (store.bio.isNotEmpty && compact) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            store.bio,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTextSize.small,
              color: AppColors.secondaryText,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStoreActions(NearbyStore store) {
    final loadingDirections = _directionsStoreId == store.id;
    // Derived from the theme so the labels keep the app's Poppins typeface.
    final labelStyle = Theme.of(context)
        .textTheme
        .labelLarge
        ?.copyWith(fontSize: AppTextSize.body, fontWeight: FontWeight.w700);

    // Directions is the filled BagsakAni green button; View Store is the
    // outlined secondary action, so the two never read as the same thing.
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            child: ElevatedButton.icon(
              onPressed: loadingDirections ? null : () => _openDirections(store),
              icon: loadingDirections
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : const Icon(Icons.directions_rounded, size: 22),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.directions),
              ),
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: AppColors.brightAccent,
                disabledForegroundColor: AppColors.onPrimary,
                // The app theme's Size.fromHeight means "infinitely wide",
                // which a Row cannot lay out.
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                textStyle: labelStyle,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: SizedBox(
            child: OutlinedButton(
              onPressed: () => _openStore(store),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surface,
                side: BorderSide(color: AppColors.primaryGreen),
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                textStyle: labelStyle,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.storefront_rounded, size: 22),
                    SizedBox(width: AppSpace.sm),
                    Text(l10n.viewStore),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _storeAvatar(NearbyStore store, {required double radius}) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xxs),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: UserAvatar(imageUrl: store.imageUrl, radius: radius),
    );
  }

  // LIST VIEW ----------------------------------------------------------------

  Widget _buildListView(List<NearbyStore> visible) {
    if (_isLoadingStores && !_hasLoadedOnce) {
      return SkeletonList(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.lg, AppSpace.lg),
        itemCount: 5,
        semanticLabel: l10n.loadingStores,
        itemBuilder: (_, _) => const SkeletonListCard(),
      );
    }

    if (_storeError != null && _stores.isEmpty) {
      return _CenteredState(
        icon: Icons.cloud_off_rounded,
        title: l10n.couldNotLoadStores,
        message: _storeError!,
        actionLabel: l10n.tryAgain,
        onAction: _loadStores,
      );
    }

    if (visible.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primaryGreen,
        onRefresh: _loadStores,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: _buildEmptyStatusCard(forMap: false),
            ),
          ),
        ),
      );
    }

    final sortLabel = _buyerLocation != null ? l10n.nearestFirst : l10n.aToZ;

    return RefreshIndicator(
      color: AppColors.primaryGreen,
      onRefresh: _loadStores,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.md, AppSpace.md, AppSpace.xl),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${visible.length} ${visible.length == 1 ? 'store' : 'stores'}',
                  style: TextStyle(
                    fontSize: AppTextSize.body,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              Text(
                sortLabel,
                style: context.text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          ResponsiveWrapGrid(
            minItemWidth: 320,
            spacing: 12,
            runSpacing: 12,
            children: [for (final store in visible) _buildListCard(store)],
          ),
        ],
      ),
    );
  }

  Widget _buildListCard(NearbyStore store) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => _openStore(store),
        child: Container(
          padding: const EdgeInsets.all(AppSpace.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _storeAvatar(store, radius: 26),
                  const SizedBox(width: AppSpace.md),
                  Expanded(child: _buildStoreDetails(store, compact: true)),
                  IconButton(
                    tooltip: l10n.showOnMap,
                    onPressed: () {
                      setState(() => _isListView = false);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _selectStore(store);
                      });
                    },
                    icon: Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primaryGreen,
                      size: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              _buildStoreActions(store),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Small building blocks
// -----------------------------------------------------------------------------

/// Why the buyer's location could not be used, worded for the buyer, with the
/// single action most likely to fix it.
class _LocationIssue {
  final LocationPermissionState state;
  final String message;
  final String actionLabel;

  const _LocationIssue(this.state, this.message, this.actionLabel);

  factory _LocationIssue.fromState(LocationPermissionState state) {
    final why = l10n.youCanStillBrowseTheMap;
    switch (state) {
      case LocationPermissionState.deniedForever:
        return _LocationIssue(
          LocationPermissionState.deniedForever,
          l10n.locationAccessIsTurnedOffFor(why),
          l10n.openSettings,
        );
      case LocationPermissionState.serviceDisabled:
        return _LocationIssue(
          LocationPermissionState.serviceDisabled,
          l10n.yourDeviceLocationIsSwitchedOff(why),
          l10n.turnOnLocation,
        );
      case LocationPermissionState.denied:
        return _LocationIssue(
          LocationPermissionState.denied,
          l10n.locationPermissionWasNotAllowed(why),
          l10n.allowLocation,
        );
      case LocationPermissionState.granted:
      case LocationPermissionState.unavailable:
        return _LocationIssue(
          LocationPermissionState.unavailable,
          l10n.weCouldNotGetYourLocation(why),
          l10n.tryAgain,
        );
    }
  }
}

class _FilterChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool busy;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.onPrimary : AppColors.primaryText;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primaryGreen : AppColors.surface,
        elevation: selected ? 2 : 1,
        shadowColor: AppColors.shadow.withValues(alpha: 0.26),
        shape: StadiumBorder(
          side: BorderSide(color: selected ? AppColors.primaryGreen : AppColors.border),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: foreground,
                      ),
                    )
                  else
                    Icon(
                      icon,
                      size: 19,
                      color: selected ? AppColors.onPrimary : AppColors.primaryGreen,
                    ),
                  const SizedBox(width: AppSpace.sm),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: AppTextSize.body,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool busy;
  final bool highlighted;

  const _RoundMapButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.busy = false,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        // A soft green fill marks "your location is on the map".
        color: highlighted ? AppColors.elevatedSurface : AppColors.surface,
        elevation: 3,
        shadowColor: AppColors.shadow.withValues(alpha: 0.26),
        shape: CircleBorder(
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 52,
            height: 52,
            child: busy
                ? Padding(
                    padding: EdgeInsets.all(AppSpace.lg),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.primaryGreen,
                    ),
                  )
                : Icon(icon, size: 26, color: AppColors.primaryGreen),
          ),
        ),
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final bool bold;
  final double iconSize;

  const _InfoTag({
    required this.icon,
    required this.text,
    required this.color,
    this.bold = false,
    this.iconSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: color),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTextSize.small,
              color: color,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _CenteredState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _CenteredState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.secondaryText),
            const SizedBox(height: AppSpace.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.titleMedium,
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTextSize.body,
                color: AppColors.primaryText,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpace.lg),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.primaryGreen),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Reports its child's laid-out size, so the map can keep its attribution
/// clear of the preview card whatever the card's height (long names, large
/// font scales).
class _MeasureSize extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const _MeasureSize({required this.onChange, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMeasureSize renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class _RenderMeasureSize extends RenderProxyBox {
  ValueChanged<Size> onChange;
  Size? _last;

  _RenderMeasureSize(this.onChange);

  @override
  void performLayout() {
    super.performLayout();
    final current = size;
    if (_last == current) return;
    _last = current;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(current));
  }
}
