import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fil.dart';
import 'app_localizations_hil.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fil'),
    Locale('hil'),
  ];

  /// No description provided for @aBagsakaniAdminReviewsAndApproves.
  ///
  /// In en, this message translates to:
  /// **'A BagsakAni admin reviews and approves'**
  String get aBagsakaniAdminReviewsAndApproves;

  /// No description provided for @aBagsakaniAdminWillReviewYour.
  ///
  /// In en, this message translates to:
  /// **'A BagsakAni admin will review your checks. We will send you a notification when they are done. You can keep selling in the meantime.'**
  String get aBagsakaniAdminWillReviewYour;

  /// No description provided for @aBuyerCanCancelInThe.
  ///
  /// In en, this message translates to:
  /// **'A buyer can cancel in the app while the order is Pre-order, Waiting for the seller or Preparing. Once it is Ready or Completed it can no longer be cancelled in the app.'**
  String get aBuyerCanCancelInThe;

  /// No description provided for @aCorrectCodeShowsYouCan.
  ///
  /// In en, this message translates to:
  /// **'A correct code shows you can receive texts on this number. It does not prove who owns the SIM or your ID. Your identity is confirmed by the ID and selfie checks and an admin review.'**
  String get aCorrectCodeShowsYouCan;

  /// No description provided for @aLowercaseLetterAZ.
  ///
  /// In en, this message translates to:
  /// **'A lowercase letter (a–z)'**
  String get aLowercaseLetterAZ;

  /// No description provided for @aNewCodeIsOnIts.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way. Check your inbox and spam folder.'**
  String get aNewCodeIsOnIts;

  /// No description provided for @aNewLinkIsOnIts.
  ///
  /// In en, this message translates to:
  /// **'A new link is on its way. Check your inbox and spam folder.'**
  String get aNewLinkIsOnIts;

  /// No description provided for @aNumber09.
  ///
  /// In en, this message translates to:
  /// **'A number (0–9)'**
  String get aNumber09;

  /// No description provided for @aRecordThatYourEmailUsed.
  ///
  /// In en, this message translates to:
  /// **'A record that your email used the free trial, so it cannot be claimed again.'**
  String get aRecordThatYourEmailUsed;

  /// No description provided for @aRequestSubmittedBeforeAPrice.
  ///
  /// In en, this message translates to:
  /// **'A request submitted before a price change keeps the price it was submitted with.'**
  String get aRequestSubmittedBeforeAPrice;

  /// No description provided for @aSellerSShopLocationIs.
  ///
  /// In en, this message translates to:
  /// **'A seller\'s pickup point is shown to buyers. Sellers can remove their shop from the map.'**
  String get aSellerSShopLocationIs;

  /// No description provided for @aSpecialCharacterEG.
  ///
  /// In en, this message translates to:
  /// **'A special character (e.g. ! @ # \$ %)'**
  String get aSpecialCharacterEG;

  /// No description provided for @aStoreBannerIsPartOf.
  ///
  /// In en, this message translates to:
  /// **'A store banner is part of the Pro and Premium plans.'**
  String get aStoreBannerIsPartOf;

  /// No description provided for @aSubscriptionProvidesAccessForIts.
  ///
  /// In en, this message translates to:
  /// **'A subscription provides access for its purchased period and does not automatically qualify for a prorated refund when you stop using the service.'**
  String get aSubscriptionProvidesAccessForIts;

  /// No description provided for @aToZ.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get aToZ;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutApartStraightLine.
  ///
  /// In en, this message translates to:
  /// **'About {distance} apart (straight line)'**
  String aboutApartStraightLine(Object? distance);

  /// No description provided for @aboutAwayStraightLine.
  ///
  /// In en, this message translates to:
  /// **'About {distanceKm} away (straight line)'**
  String aboutAwayStraightLine(Object? distanceKm);

  /// No description provided for @aboutBagsakani.
  ///
  /// In en, this message translates to:
  /// **'About BagsakAni'**
  String get aboutBagsakani;

  /// No description provided for @aboutFarmProduce.
  ///
  /// In en, this message translates to:
  /// **'About Farm & Produce'**
  String get aboutFarmProduce;

  /// No description provided for @aboutMyShop.
  ///
  /// In en, this message translates to:
  /// **'About my shop'**
  String get aboutMyShop;

  /// No description provided for @aboutThisProduct.
  ///
  /// In en, this message translates to:
  /// **'About this product'**
  String get aboutThisProduct;

  /// No description provided for @aboutThisShop.
  ///
  /// In en, this message translates to:
  /// **'About this shop'**
  String get aboutThisShop;

  /// No description provided for @acceptOrder.
  ///
  /// In en, this message translates to:
  /// **'Accept Order'**
  String get acceptOrder;

  /// No description provided for @acceptableUseOfBuyerSellerChat.
  ///
  /// In en, this message translates to:
  /// **'Acceptable use of buyer-seller chat.'**
  String get acceptableUseOfBuyerSellerChat;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'{title} account. {description}'**
  String account(Object? title, Object? description);

  /// No description provided for @accountCreatedNextSetUpYour.
  ///
  /// In en, this message translates to:
  /// **'Account created! Next, set up your shop.'**
  String get accountCreatedNextSetUpYour;

  /// No description provided for @accountCreatedPleaseLogIn.
  ///
  /// In en, this message translates to:
  /// **'Account created. Please log in.'**
  String get accountCreatedPleaseLogIn;

  /// No description provided for @accountCreatedPleaseLogInTo.
  ///
  /// In en, this message translates to:
  /// **'Account created. Please log in to set up your shop.'**
  String get accountCreatedPleaseLogInTo;

  /// No description provided for @accountCreatedWelcomeToBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Account created! Welcome to BagsakAni.'**
  String get accountCreatedWelcomeToBagsakani;

  /// No description provided for @accountData.
  ///
  /// In en, this message translates to:
  /// **'Account & data'**
  String get accountData;

  /// No description provided for @accountDataRights.
  ///
  /// In en, this message translates to:
  /// **'Account & Data Rights'**
  String get accountDataRights;

  /// No description provided for @accountDeletionOrCancellationDoesNot.
  ///
  /// In en, this message translates to:
  /// **'Account deletion or cancellation does not by itself create a refund entitlement for an already activated subscription.'**
  String get accountDeletionOrCancellationDoesNot;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'{provider} account name'**
  String accountName(Object? provider);

  /// No description provided for @accountYourNameEmailAddressPassword.
  ///
  /// In en, this message translates to:
  /// **'Account: your name, email address, password (stored in hashed form, never as plain text), optional phone number, profile photo and email verification status.'**
  String get accountYourNameEmailAddressPassword;

  /// No description provided for @accountsTheyFollowWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Accounts they follow will appear here.'**
  String get accountsTheyFollowWillAppearHere;

  /// No description provided for @accuracyAboutM.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: about {accuracy} m'**
  String accuracyAboutM(Object? accuracy);

  /// No description provided for @acquiringCurrentGpsLocationIn4th.
  ///
  /// In en, this message translates to:
  /// **'Acquiring current GPS location in 4th District...'**
  String get acquiringCurrentGpsLocationIn4th;

  /// No description provided for @activateBagsakPresyoNow.
  ///
  /// In en, this message translates to:
  /// **'Activate Bagsak Presyo Now'**
  String get activateBagsakPresyoNow;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get active;

  /// No description provided for @active2.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active2;

  /// No description provided for @active3.
  ///
  /// In en, this message translates to:
  /// **'{name} Active'**
  String active3(Object? name);

  /// No description provided for @activeOnly.
  ///
  /// In en, this message translates to:
  /// **'Active only'**
  String get activeOnly;

  /// No description provided for @activeOrders.
  ///
  /// In en, this message translates to:
  /// **'Active Orders'**
  String get activeOrders;

  /// No description provided for @activeUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {expiresAt}'**
  String activeUntil(Object? expiresAt);

  /// No description provided for @activeUntil2.
  ///
  /// In en, this message translates to:
  /// **'Active until {expiresAt}.'**
  String activeUntil2(Object? expiresAt);

  /// No description provided for @ad.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get ad;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addACoverPhotoAndSave.
  ///
  /// In en, this message translates to:
  /// **'Add a cover photo and save the product to analyze freshness.'**
  String get addACoverPhotoAndSave;

  /// No description provided for @addAMessageOptional.
  ///
  /// In en, this message translates to:
  /// **'Add a message (optional)'**
  String get addAMessageOptional;

  /// No description provided for @addAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addAPhoto;

  /// No description provided for @addAShortDescriptionOfYour.
  ///
  /// In en, this message translates to:
  /// **'Add a short description of your shop.'**
  String get addAShortDescriptionOfYour;

  /// No description provided for @addAStoreBannerSetOpening.
  ///
  /// In en, this message translates to:
  /// **'Add a store banner, set opening hours and days, and cap daily deliveries.'**
  String get addAStoreBannerSetOpening;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddress;

  /// No description provided for @addAnotherPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add another photo'**
  String get addAnotherPhoto;

  /// No description provided for @addBanner.
  ///
  /// In en, this message translates to:
  /// **'Add banner'**
  String get addBanner;

  /// No description provided for @addBulkTier.
  ///
  /// In en, this message translates to:
  /// **'Add bulk tier'**
  String get addBulkTier;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get addLocation;

  /// No description provided for @addMyStore.
  ///
  /// In en, this message translates to:
  /// **'Add My Store'**
  String get addMyStore;

  /// No description provided for @addNewCategory.
  ///
  /// In en, this message translates to:
  /// **'+ Add New Category'**
  String get addNewCategory;

  /// No description provided for @addNewCategory2.
  ///
  /// In en, this message translates to:
  /// **'Add New Category'**
  String get addNewCategory2;

  /// No description provided for @addOneSoTheSellerKnows.
  ///
  /// In en, this message translates to:
  /// **'Add one so the seller knows where to bring your order.'**
  String get addOneSoTheSellerKnows;

  /// No description provided for @addOption.
  ///
  /// In en, this message translates to:
  /// **'Add Option'**
  String get addOption;

  /// No description provided for @addPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Add Payment Method'**
  String get addPaymentMethod;

  /// No description provided for @addPaymentMethodTapped.
  ///
  /// In en, this message translates to:
  /// **'Add Payment Method tapped'**
  String get addPaymentMethodTapped;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @addPhotosOptional.
  ///
  /// In en, this message translates to:
  /// **'Add photos (optional)'**
  String get addPhotosOptional;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// No description provided for @addProduct2.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct2;

  /// No description provided for @addProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Product Photo'**
  String get addProductPhoto;

  /// No description provided for @addStorePhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Store Photo'**
  String get addStorePhoto;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to cart'**
  String addToCart(Object? name);

  /// No description provided for @addToCart2.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart2;

  /// No description provided for @addToCart3.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart3;

  /// No description provided for @addToCartVsOrders.
  ///
  /// In en, this message translates to:
  /// **'Add to cart vs orders'**
  String get addToCartVsOrders;

  /// No description provided for @addUpTo10FarmsPickup.
  ///
  /// In en, this message translates to:
  /// **'Add up to 10 farms, pickup points, stores or warehouses. Saved locations are kept if your plan changes.'**
  String get addUpTo10FarmsPickup;

  /// No description provided for @addYourFirstHarvestSoBuyers.
  ///
  /// In en, this message translates to:
  /// **'Add your first harvest so buyers can find it.'**
  String get addYourFirstHarvestSoBuyers;

  /// No description provided for @addYourStore.
  ///
  /// In en, this message translates to:
  /// **'Add Your Store'**
  String get addYourStore;

  /// No description provided for @addYourStoreLocation.
  ///
  /// In en, this message translates to:
  /// **'Add your pickup point'**
  String get addYourStoreLocation;

  /// No description provided for @addYourStoreSoBuyersCan.
  ///
  /// In en, this message translates to:
  /// **'Add your store so buyers can discover you on the BagsakAni map.'**
  String get addYourStoreSoBuyersCan;

  /// No description provided for @addYourStoreToTheMap.
  ///
  /// In en, this message translates to:
  /// **'Add your store to the map'**
  String get addYourStoreToTheMap;

  /// No description provided for @addYourStoreToTheNearby.
  ///
  /// In en, this message translates to:
  /// **'Add your store to the Nearby Stores map'**
  String get addYourStoreToTheNearby;

  /// No description provided for @addedOfItemsSomeAreNo.
  ///
  /// In en, this message translates to:
  /// **'Added {added} of {count} items. Some are no longer available.'**
  String addedOfItemsSomeAreNo(Object? added, Object? count);

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get addedToCart;

  /// No description provided for @addingTheBackHelpsTheCheck.
  ///
  /// In en, this message translates to:
  /// **'Adding the back helps the check.'**
  String get addingTheBackHelpsTheCheck;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @address2.
  ///
  /// In en, this message translates to:
  /// **'Address *'**
  String get address2;

  /// No description provided for @addressNotFoundYourPinWill.
  ///
  /// In en, this message translates to:
  /// **'Address not found. Your pin will still be saved.'**
  String get addressNotFoundYourPinWill;

  /// No description provided for @addressesSavedDeliveryAddressesRecipientName.
  ///
  /// In en, this message translates to:
  /// **'Addresses: saved delivery addresses, recipient name and phone, delivery notes, and the drop-off point you pin on the map.'**
  String get addressesSavedDeliveryAddressesRecipientName;

  /// No description provided for @adultSexualServices.
  ///
  /// In en, this message translates to:
  /// **'Adult sexual services.'**
  String get adultSexualServices;

  /// No description provided for @advancedAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Advanced analytics'**
  String get advancedAnalytics;

  /// No description provided for @advancedAnalyticsPriorityListingPrioritySupport.
  ///
  /// In en, this message translates to:
  /// **'Advanced analytics, priority listing, priority support, scheduled sales and store customization.'**
  String get advancedAnalyticsPriorityListingPrioritySupport;

  /// No description provided for @advancedStoreAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Advanced store analytics'**
  String get advancedStoreAnalytics;

  /// No description provided for @afterSigningUpYouWillAdd.
  ///
  /// In en, this message translates to:
  /// **'After signing up, you will add your farm or shop details for verification before you can start selling.'**
  String get afterSigningUpYouWillAdd;

  /// No description provided for @agreeOnAPlaceInChat.
  ///
  /// In en, this message translates to:
  /// **'Agree on a place in chat'**
  String get agreeOnAPlaceInChat;

  /// No description provided for @agreeOnWhereAndWhenTo.
  ///
  /// In en, this message translates to:
  /// **'Agree on where and when to meet. Message the seller below.'**
  String get agreeOnWhereAndWhenTo;

  /// No description provided for @agriBusiness.
  ///
  /// In en, this message translates to:
  /// **'Agri-Business'**
  String get agriBusiness;

  /// No description provided for @agriBusinessCooperative.
  ///
  /// In en, this message translates to:
  /// **'Agri-Business / Cooperative'**
  String get agriBusinessCooperative;

  /// No description provided for @aiAssistedCheckOfVisibleAppearance.
  ///
  /// In en, this message translates to:
  /// **'AI-assisted check of visible appearance only — not a laboratory test, and not a food-safety guarantee.'**
  String get aiAssistedCheckOfVisibleAppearance;

  /// No description provided for @aiCanMakeMistakesResultsAre.
  ///
  /// In en, this message translates to:
  /// **'AI can make mistakes. Results are estimates and should be verified before making decisions.'**
  String get aiCanMakeMistakesResultsAre;

  /// No description provided for @aiCheckOfThePhotoS.
  ///
  /// In en, this message translates to:
  /// **'AI check of the photo\'s visible freshness. Not a food-safety guarantee.'**
  String get aiCheckOfThePhotoS;

  /// No description provided for @aiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI disclaimer'**
  String get aiDisclaimer;

  /// No description provided for @aiFreshness.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness'**
  String get aiFreshness;

  /// No description provided for @aiFreshnessCheck.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Check'**
  String get aiFreshnessCheck;

  /// No description provided for @aiFreshnessScan.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Scan'**
  String get aiFreshnessScan;

  /// No description provided for @aiFreshnessScan0RemainingYou.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Scan: 0 remaining. You have used all scans included in your plan.'**
  String get aiFreshnessScan0RemainingYou;

  /// No description provided for @aiFreshnessScannerPolicy.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Scanner Policy'**
  String get aiFreshnessScannerPolicy;

  /// No description provided for @aiFreshnessScannerProductPhotosYou.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Scanner: product photos you submit for a scan, the result (status and score) and how many scans you have used.'**
  String get aiFreshnessScannerProductPhotosYou;

  /// No description provided for @aiFreshnessScans.
  ///
  /// In en, this message translates to:
  /// **'{aiScans} AI Freshness Scans {aiScanPeriod}'**
  String aiFreshnessScans(Object? aiScans, Object? aiScanPeriod);

  /// No description provided for @aiFreshnessScans2.
  ///
  /// In en, this message translates to:
  /// **'{aiScans} AI Freshness Scans'**
  String aiFreshnessScans2(Object? aiScans);

  /// No description provided for @aiFreshnessScansAreIncludedIn.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Scans are included in every seller plan. Pro gives {aiScans} {aiScanPeriod}.'**
  String aiFreshnessScansAreIncludedIn(Object? aiScans, Object? aiScanPeriod);

  /// No description provided for @aiFreshnessScansAreNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Scans are not available on this account.'**
  String get aiFreshnessScansAreNotAvailable;

  /// No description provided for @aiFreshnessScansAreNotAvailable2.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness Scans are not available on this account'**
  String get aiFreshnessScansAreNotAvailable2;

  /// No description provided for @aiScanUsageLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness: {remaining} / {limit} scans remaining'**
  String aiScanUsageLabel(Object? remaining, Object? limit);

  /// No description provided for @aiScanUsageLabelBonus.
  ///
  /// In en, this message translates to:
  /// **'AI Freshness: {remaining} / {limit} scans remaining (+{bonus} bonus)'**
  String aiScanUsageLabelBonus(Object? remaining, Object? limit, Object? bonus);

  /// No description provided for @aiScansThatFailWithAn.
  ///
  /// In en, this message translates to:
  /// **'AI scans that fail with an error, or whose photo the AI cannot use, are not counted against your allowance.'**
  String get aiScansThatFailWithAn;

  /// No description provided for @alertNearbyBuyersWhenThisIs.
  ///
  /// In en, this message translates to:
  /// **'Alert nearby buyers when this is published.'**
  String get alertNearbyBuyersWhenThisIs;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allAutomatedChecksAreDoneWe.
  ///
  /// In en, this message translates to:
  /// **'All automated checks are done. We will notify you when a BagsakAni admin has reviewed your verification.'**
  String get allAutomatedChecksAreDoneWe;

  /// No description provided for @allFourCornersOfMyId.
  ///
  /// In en, this message translates to:
  /// **'All four corners of my ID are in the photo and the words are clear.'**
  String get allFourCornersOfMyId;

  /// No description provided for @allStores.
  ///
  /// In en, this message translates to:
  /// **'All Stores'**
  String get allStores;

  /// No description provided for @allTowns.
  ///
  /// In en, this message translates to:
  /// **'All towns'**
  String get allTowns;

  /// No description provided for @allowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow Location'**
  String get allowLocation;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @alreadyScannedYouCanScanIt.
  ///
  /// In en, this message translates to:
  /// **'Already scanned. You can scan it again.'**
  String get alreadyScannedYouCanScanIt;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @amount2.
  ///
  /// In en, this message translates to:
  /// **'Amount: {amount}'**
  String amount2(Object? amount);

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid (₱)'**
  String get amountPaid;

  /// No description provided for @anAccountWithThisEmailAlready.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try logging in instead.'**
  String get anAccountWithThisEmailAlready;

  /// No description provided for @anAdminWillCheckYourPayment.
  ///
  /// In en, this message translates to:
  /// **'An admin will check your payment. Your plan becomes active only after it is approved.'**
  String get anAdminWillCheckYourPayment;

  /// No description provided for @anAdministratorChecksThePaymentThe.
  ///
  /// In en, this message translates to:
  /// **'An administrator checks the payment. The plan starts only when the request is Approved. If the payment cannot be confirmed, or the amount paid does not match the plan price, the request may be Rejected.'**
  String get anAdministratorChecksThePaymentThe;

  /// No description provided for @anAdministratorReviewsTheRequestAnd.
  ///
  /// In en, this message translates to:
  /// **'An administrator reviews the request and marks it Approved or Rejected (with a reason).'**
  String get anAdministratorReviewsTheRequestAnd;

  /// No description provided for @anUppercaseLetterAZ.
  ///
  /// In en, this message translates to:
  /// **'An uppercase letter (A–Z)'**
  String get anUppercaseLetterAZ;

  /// No description provided for @analysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis: {analysis}'**
  String analysis(Object? analysis);

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @analyzeFreshness.
  ///
  /// In en, this message translates to:
  /// **'Analyze Freshness'**
  String get analyzeFreshness;

  /// No description provided for @analyzeFreshnessAfterSaving.
  ///
  /// In en, this message translates to:
  /// **'Analyze freshness after saving ({aiScanUsageLabel})'**
  String analyzeFreshnessAfterSaving(Object? aiScanUsageLabel);

  /// No description provided for @analyzingFreshness.
  ///
  /// In en, this message translates to:
  /// **'Analyzing freshness...'**
  String get analyzingFreshness;

  /// No description provided for @analyzingFreshness2.
  ///
  /// In en, this message translates to:
  /// **'Analyzing freshness'**
  String get analyzingFreshness2;

  /// No description provided for @andItsMessagesWillBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and its messages will be deleted.'**
  String andItsMessagesWillBeDeleted(Object? title);

  /// No description provided for @anitaWavingHello.
  ///
  /// In en, this message translates to:
  /// **'Anita waving hello'**
  String get anitaWavingHello;

  /// No description provided for @anyBagsakPresyoDealsToday.
  ///
  /// In en, this message translates to:
  /// **'Any Bagsak Presyo deals today?'**
  String get anyBagsakPresyoDealsToday;

  /// No description provided for @anyOtherProductOrServiceThat.
  ///
  /// In en, this message translates to:
  /// **'Any other product or service that BagsakAni determines is illegal, unsafe, fraudulent, or inappropriate for the marketplace.'**
  String get anyOtherProductOrServiceThat;

  /// No description provided for @anyPendingSubscriptionRequestIsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Any pending subscription request is cancelled.'**
  String get anyPendingSubscriptionRequestIsCancelled;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'App name'**
  String get appName;

  /// No description provided for @appearOnTheNearbyStoresMap.
  ///
  /// In en, this message translates to:
  /// **'Appear on the Nearby Stores map'**
  String get appearOnTheNearbyStoresMap;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @applicationSent.
  ///
  /// In en, this message translates to:
  /// **'Application sent!'**
  String get applicationSent;

  /// No description provided for @appliesAfterTheTrialOrWhen.
  ///
  /// In en, this message translates to:
  /// **'Applies after the trial, or when a paid plan ends.'**
  String get appliesAfterTheTrialOrWhen;

  /// No description provided for @applyAgain.
  ///
  /// In en, this message translates to:
  /// **'Apply again'**
  String get applyAgain;

  /// No description provided for @applyToSell.
  ///
  /// In en, this message translates to:
  /// **'Apply to sell'**
  String get applyToSell;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @approved2.
  ///
  /// In en, this message translates to:
  /// **'Approved: {approved}'**
  String approved2(Object? approved);

  /// No description provided for @approvedRefundsAreHandledByBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Approved refunds are handled by BagsakAni administrators using the applicable payment process.'**
  String get approvedRefundsAreHandledByBagsakani;

  /// No description provided for @approvedShopsWithASavedLocation.
  ///
  /// In en, this message translates to:
  /// **'Your pickup point shows on the buyers\' BagsakAni Map once your shop is approved. Where buyers and riders collect your goods: a market stall, store, barangay hall or your farm gate. Choose a public place; don\'t pin your house.'**
  String get approvedShopsWithASavedLocation;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @areYouSureYouWantTo.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your BagsakAni account?'**
  String get areYouSureYouWantTo;

  /// No description provided for @areYouSureYouWantTo2.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this payment method?'**
  String get areYouSureYouWantTo2;

  /// No description provided for @arrangingOrdersDeliveryPickupAndMeet.
  ///
  /// In en, this message translates to:
  /// **'Arranging orders, delivery, pickup and meet-ups.'**
  String get arrangingOrdersDeliveryPickupAndMeet;

  /// No description provided for @asOf.
  ///
  /// In en, this message translates to:
  /// **'As of {year}-{month}-{day} {asOf}'**
  String asOf(Object? year, Object? month, Object? day, Object? asOf);

  /// No description provided for @ask.
  ///
  /// In en, this message translates to:
  /// **'Ask {name}'**
  String ask(Object? name);

  /// No description provided for @askAboutPriceStockOrWhere.
  ///
  /// In en, this message translates to:
  /// **'Ask about price, stock or where to meet.'**
  String get askAboutPriceStockOrWhere;

  /// No description provided for @askAnita.
  ///
  /// In en, this message translates to:
  /// **'Ask Anita'**
  String get askAnita;

  /// No description provided for @askAnitaAboutProductsSellersOr.
  ///
  /// In en, this message translates to:
  /// **'Ask Anita about products, sellers or orders'**
  String get askAnitaAboutProductsSellersOr;

  /// No description provided for @askMeAboutFreshProductsAnd.
  ///
  /// In en, this message translates to:
  /// **'Ask me about fresh products and prices, farmers near you, your orders, or how BagsakAni works. Let\'s support our local farmers together!'**
  String get askMeAboutFreshProductsAnd;

  /// No description provided for @assessmentComplete.
  ///
  /// In en, this message translates to:
  /// **'Assessment complete'**
  String get assessmentComplete;

  /// No description provided for @atCheckoutChooseToMeetUp.
  ///
  /// In en, this message translates to:
  /// **'At checkout, choose to meet up with the seller, pick up at the store, or have it delivered (when the seller delivers).'**
  String get atCheckoutChooseToMeetUp;

  /// No description provided for @attachPhotoOfDtiBusinessPermit.
  ///
  /// In en, this message translates to:
  /// **'Attach photo of DTI / Business Permit'**
  String get attachPhotoOfDtiBusinessPermit;

  /// No description provided for @attachPhotoOfFarmerIdGov.
  ///
  /// In en, this message translates to:
  /// **'Attach photo of Farmer ID / Gov ID'**
  String get attachPhotoOfFarmerIdGov;

  /// No description provided for @attachVerificationDocument.
  ///
  /// In en, this message translates to:
  /// **'Attach Verification Document'**
  String get attachVerificationDocument;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @authenticationCredentialsWereNotProvidedOr.
  ///
  /// In en, this message translates to:
  /// **'Authentication credentials were not provided or have expired.'**
  String get authenticationCredentialsWereNotProvidedOr;

  /// No description provided for @authoritiesWhenRequiredByLaw.
  ///
  /// In en, this message translates to:
  /// **'Authorities, when required by law.'**
  String get authoritiesWhenRequiredByLaw;

  /// No description provided for @authorizedRepresentativeName.
  ///
  /// In en, this message translates to:
  /// **'Authorized Representative Name'**
  String get authorizedRepresentativeName;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @availableForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Available for Delivery'**
  String get availableForDelivery;

  /// No description provided for @availablePlans.
  ///
  /// In en, this message translates to:
  /// **'Available plans'**
  String get availablePlans;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @awaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get awaitingApproval;

  /// No description provided for @away.
  ///
  /// In en, this message translates to:
  /// **'{formatted} away'**
  String away(Object? formatted);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backOfYourIdOptional.
  ///
  /// In en, this message translates to:
  /// **'Back of your ID (optional)'**
  String get backOfYourIdOptional;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @backToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Log in'**
  String get backToLogIn;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @backToLogin2.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin2;

  /// No description provided for @bagsakPresyoDeals.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo deals'**
  String get bagsakPresyoDeals;

  /// No description provided for @bagsakPresyoIsLiveForThis.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo is live for this product.'**
  String get bagsakPresyoIsLiveForThis;

  /// No description provided for @bagsakPresyoIsOnNearbyBuyers.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo is on. Nearby buyers are being alerted.'**
  String get bagsakPresyoIsOnNearbyBuyers;

  /// No description provided for @bagsakPresyoOfferEndedProductReverted.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo offer ended. Product reverted to regular price.'**
  String get bagsakPresyoOfferEndedProductReverted;

  /// No description provided for @bagsakPresyoOn.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo on ({count})'**
  String bagsakPresyoOn(Object? count);

  /// No description provided for @bagsakPresyoPrice.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo Price  (₱)'**
  String get bagsakPresyoPrice;

  /// No description provided for @bagsakPresyoPrice2.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo Price (₱)'**
  String get bagsakPresyoPrice2;

  /// No description provided for @bagsakPresyoPriceMustBeStrictly.
  ///
  /// In en, this message translates to:
  /// **'Bagsak Presyo price must be strictly lower than regular price ({regularPrice})'**
  String bagsakPresyoPriceMustBeStrictly(Object? regularPrice);

  /// No description provided for @bagsakaniAccount.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni account'**
  String get bagsakaniAccount;

  /// No description provided for @bagsakaniAccountsAreOnlyAvailableTo.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni accounts are only available to people who meet the age requirement in our Terms & Conditions.'**
  String get bagsakaniAccountsAreOnlyAvailableTo;

  /// No description provided for @bagsakaniBuyer.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni Buyer'**
  String get bagsakaniBuyer;

  /// No description provided for @bagsakaniCollectsOnlyTheInformationNeeded.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni collects only the information needed to run the marketplace: your account, your orders, and the tools you choose to use.'**
  String get bagsakaniCollectsOnlyTheInformationNeeded;

  /// No description provided for @bagsakaniDoesNotCollectOrHold.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni does not collect or hold payment for orders.'**
  String get bagsakaniDoesNotCollectOrHold;

  /// No description provided for @bagsakaniDoesNotCurrentlyChargeSellers.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni does not currently charge sellers a percentage commission ({sellerCommissionPercent}%) on individual product sales.'**
  String bagsakaniDoesNotCurrentlyChargeSellers(
    Object? sellerCommissionPercent,
  );

  /// No description provided for @bagsakaniDoesNotSellYourPersonal.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni does not sell your personal information.'**
  String get bagsakaniDoesNotSellYourPersonal;

  /// No description provided for @bagsakaniHelp.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni Help'**
  String get bagsakaniHelp;

  /// No description provided for @bagsakaniHelpDocumentation.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni help documentation'**
  String get bagsakaniHelpDocumentation;

  /// No description provided for @bagsakaniIsAMarketplaceThatConnects.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni is a marketplace that connects buyers with local farmers and sellers. Sellers — not BagsakAni — sell the products and are responsible for them. The Buyer Policy and Seller Policy below form part of these Terms.'**
  String get bagsakaniIsAMarketplaceThatConnects;

  /// No description provided for @bagsakaniIsNotResponsibleForDecisions.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni is not responsible for decisions made solely on the basis of an AI assessment. Scan allowances depend on the seller\'s plan; see the Subscription Policy.'**
  String get bagsakaniIsNotResponsibleForDecisions;

  /// No description provided for @bagsakaniLogo.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni logo'**
  String get bagsakaniLogo;

  /// No description provided for @bagsakaniMayRemoveContentRestrictFeatures.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni may remove content, restrict features, or suspend or close an account that breaks these Terms or puts other users at risk.'**
  String get bagsakaniMayRemoveContentRestrictFeatures;

  /// No description provided for @bagsakaniMayRemoveOrHideListings.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni may remove or hide listings that break this policy and may restrict the seller\'s account. BagsakAni is not a government regulator; serious safety or legal concerns should also be reported to the proper authorities.'**
  String get bagsakaniMayRemoveOrHideListings;

  /// No description provided for @bagsakaniMayRemoveReviewsThatBreak.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni may remove reviews that break this policy.'**
  String get bagsakaniMayRemoveReviewsThatBreak;

  /// No description provided for @bagsakaniNeverAsksForYourCard.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni never asks for your card number, PIN, OTP or e-wallet password in chat.'**
  String get bagsakaniNeverAsksForYourCard;

  /// No description provided for @bagsakaniProhibitsListingsInvolving.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni prohibits listings involving:'**
  String get bagsakaniProhibitsListingsInvolving;

  /// No description provided for @bagsakaniProvidesTheAppAsIs.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni provides the app \"as is\". To the extent allowed by law, BagsakAni is not responsible for the quality, safety or legality of products sold by sellers, for arrangements made between users, or for losses caused by relying on AI assessments. Nothing in these Terms limits rights you have under Philippine consumer law.'**
  String get bagsakaniProvidesTheAppAsIs;

  /// No description provided for @bagsakaniSCurrentMonetizationComesFrom.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni\'s current monetization comes from its subscription plans rather than a commission on each sale.'**
  String get bagsakaniSCurrentMonetizationComesFrom;

  /// No description provided for @bagsakaniVersion100.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni version 1.0.0'**
  String get bagsakaniVersion100;

  /// No description provided for @banner.
  ///
  /// In en, this message translates to:
  /// **'Banner'**
  String get banner;

  /// No description provided for @bannerOperatingDaysAndDeliveryCapacity.
  ///
  /// In en, this message translates to:
  /// **'Banner, operating days and delivery capacity.'**
  String get bannerOperatingDaysAndDeliveryCapacity;

  /// No description provided for @bannerRemoved.
  ///
  /// In en, this message translates to:
  /// **'Banner removed.'**
  String get bannerRemoved;

  /// No description provided for @bannerSavedBuyersSeeItOn.
  ///
  /// In en, this message translates to:
  /// **'Banner saved. Buyers see it on your shop.'**
  String get bannerSavedBuyersSeeItOn;

  /// No description provided for @barangay.
  ///
  /// In en, this message translates to:
  /// **'Barangay'**
  String get barangay;

  /// No description provided for @barangayStreetOrLandmark.
  ///
  /// In en, this message translates to:
  /// **'Barangay, street or landmark'**
  String get barangayStreetOrLandmark;

  /// No description provided for @basedOnThePhotoSVisible.
  ///
  /// In en, this message translates to:
  /// **'Based on the photo\'s visible appearance only. Not a food-safety guarantee.'**
  String get basedOnThePhotoSVisible;

  /// No description provided for @basicSalesSummaryReminders.
  ///
  /// In en, this message translates to:
  /// **'Basic sales summary & reminders'**
  String get basicSalesSummaryReminders;

  /// No description provided for @basicSalesSummaryRemindersNewHarvest.
  ///
  /// In en, this message translates to:
  /// **'Basic sales summary, reminders, new-harvest alerts, bulk pricing, pre-orders, and showing your shop on the map.'**
  String get basicSalesSummaryRemindersNewHarvest;

  /// No description provided for @becomeASeller.
  ///
  /// In en, this message translates to:
  /// **'Become a Seller'**
  String get becomeASeller;

  /// No description provided for @becomeAVerifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'Become a Verified Seller'**
  String get becomeAVerifiedSeller;

  /// No description provided for @begin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get begin;

  /// No description provided for @benefitsStartOnlyWhenAnAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Benefits start only when an administrator approves the request. Buyer plans do not renew automatically and end when the term expires.'**
  String get benefitsStartOnlyWhenAnAdministrator;

  /// No description provided for @benefitsStartOnlyWhenTheRequest.
  ///
  /// In en, this message translates to:
  /// **'Benefits start only when the request is approved, and the term is counted from activation.'**
  String get benefitsStartOnlyWhenTheRequest;

  /// No description provided for @bestPriceIsAppliedAtCheckout.
  ///
  /// In en, this message translates to:
  /// **'Best price is applied at checkout.'**
  String get bestPriceIsAppliedAtCheckout;

  /// No description provided for @bestSellingProducts.
  ///
  /// In en, this message translates to:
  /// **'Best-selling products'**
  String get bestSellingProducts;

  /// No description provided for @bigDiscountsNearby.
  ///
  /// In en, this message translates to:
  /// **'Big discounts nearby'**
  String get bigDiscountsNearby;

  /// No description provided for @bonus.
  ///
  /// In en, this message translates to:
  /// **'+{bonus} bonus'**
  String bonus(Object? bonus);

  /// No description provided for @browseSearchOrderChat.
  ///
  /// In en, this message translates to:
  /// **'Browse, search, order & chat'**
  String get browseSearchOrderChat;

  /// No description provided for @browsingOrderingAndChattingDoNot.
  ///
  /// In en, this message translates to:
  /// **'Browsing, ordering and chatting do not require a paid plan. Sellers choose one of the seller plans below, and buyers may choose an optional paid buyer plan (see \"Buyer plans\").'**
  String get browsingOrderingAndChattingDoNot;

  /// No description provided for @bulkDiscount.
  ///
  /// In en, this message translates to:
  /// **'Bulk discount'**
  String get bulkDiscount;

  /// No description provided for @bulkPrices.
  ///
  /// In en, this message translates to:
  /// **'Bulk prices'**
  String get bulkPrices;

  /// No description provided for @bulkPricesMustBeLowerThan.
  ///
  /// In en, this message translates to:
  /// **'Bulk prices must be lower than the standard price and get cheaper for larger quantities.'**
  String get bulkPricesMustBeLowerThan;

  /// No description provided for @bulkPricingPreOrdersNewHarvest.
  ///
  /// In en, this message translates to:
  /// **'Bulk pricing, pre-orders, new harvest alerts'**
  String get bulkPricingPreOrdersNewHarvest;

  /// No description provided for @bulkWholesalePricingPer.
  ///
  /// In en, this message translates to:
  /// **'Bulk / wholesale pricing (per {unit})'**
  String bulkWholesalePricingPer(Object? unit);

  /// No description provided for @businessAddress.
  ///
  /// In en, this message translates to:
  /// **'Business address'**
  String get businessAddress;

  /// No description provided for @businessCooperativeName.
  ///
  /// In en, this message translates to:
  /// **'Business / Cooperative Name'**
  String get businessCooperativeName;

  /// No description provided for @businessInformation.
  ///
  /// In en, this message translates to:
  /// **'Business information'**
  String get businessInformation;

  /// No description provided for @businessVerification.
  ///
  /// In en, this message translates to:
  /// **'Business Verification'**
  String get businessVerification;

  /// No description provided for @buyAgain.
  ///
  /// In en, this message translates to:
  /// **'Buy Again'**
  String get buyAgain;

  /// No description provided for @buyFreshProduceStraightFromLocal.
  ///
  /// In en, this message translates to:
  /// **'Buy fresh produce straight from local farmers and sellers.'**
  String get buyFreshProduceStraightFromLocal;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @buyProductsFromLocalSellers.
  ///
  /// In en, this message translates to:
  /// **'Buy products from local sellers'**
  String get buyProductsFromLocalSellers;

  /// No description provided for @buyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get buyer;

  /// No description provided for @buyerIsCurrentlySharingTheirLocation.
  ///
  /// In en, this message translates to:
  /// **'Buyer is currently sharing their location.'**
  String get buyerIsCurrentlySharingTheirLocation;

  /// No description provided for @buyerIsReadyAndChoseA.
  ///
  /// In en, this message translates to:
  /// **'Buyer is ready and chose a meet-up point. Live location is off.'**
  String get buyerIsReadyAndChoseA;

  /// No description provided for @buyerLocation.
  ///
  /// In en, this message translates to:
  /// **'Buyer Location'**
  String get buyerLocation;

  /// No description provided for @buyerLocationIsTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Buyer location is temporarily unavailable.'**
  String get buyerLocationIsTemporarilyUnavailable;

  /// No description provided for @buyerLocationIsTemporarilyUnavailableShowing.
  ///
  /// In en, this message translates to:
  /// **'Buyer location is temporarily unavailable. Showing their last known location.'**
  String get buyerLocationIsTemporarilyUnavailableShowing;

  /// No description provided for @buyerMode.
  ///
  /// In en, this message translates to:
  /// **'Buyer Mode'**
  String get buyerMode;

  /// No description provided for @buyerPlans.
  ///
  /// In en, this message translates to:
  /// **'Buyer plans'**
  String get buyerPlans;

  /// No description provided for @buyerPlansChooseAPlanPay.
  ///
  /// In en, this message translates to:
  /// **'Buyer plans: choose a plan, pay through GCash, upload the receipt and submit.'**
  String get buyerPlansChooseAPlanPay;

  /// No description provided for @buyerPlansTheirPricesTermsAnd.
  ///
  /// In en, this message translates to:
  /// **'Buyer plans, their prices, terms and benefits are set by BagsakAni and shown in the app under Profile → Plan.'**
  String get buyerPlansTheirPricesTermsAnd;

  /// No description provided for @buyerPolicy.
  ///
  /// In en, this message translates to:
  /// **'Buyer Policy'**
  String get buyerPolicy;

  /// No description provided for @buyerTurnedOnSharingWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'Buyer turned on sharing. Waiting for their location…'**
  String get buyerTurnedOnSharingWaitingFor;

  /// No description provided for @buyersAndSellers.
  ///
  /// In en, this message translates to:
  /// **'Buyers and sellers'**
  String get buyersAndSellers;

  /// No description provided for @buyersAndSellersShouldAlwaysInspect.
  ///
  /// In en, this message translates to:
  /// **'Buyers and sellers should always inspect products themselves.'**
  String get buyersAndSellersShouldAlwaysInspect;

  /// No description provided for @buyersCanTrustThatBagsakaniChecked.
  ///
  /// In en, this message translates to:
  /// **'Buyers can trust that BagsakAni checked your identity.'**
  String get buyersCanTrustThatBagsakaniChecked;

  /// No description provided for @buyersCannotSeeYourBannerRight.
  ///
  /// In en, this message translates to:
  /// **'Buyers cannot see your banner right now. It shows again when you are on the Pro or Premium plan.'**
  String get buyersCannotSeeYourBannerRight;

  /// No description provided for @buyersInThe4thDistrictOf.
  ///
  /// In en, this message translates to:
  /// **'Buyers in the 4th District of Iloilo are alerted, nearest first.'**
  String get buyersInThe4thDistrictOf;

  /// No description provided for @buyersInYourDistrictCanNow.
  ///
  /// In en, this message translates to:
  /// **'Buyers in your district can now find \"{productName}\" on BagsakAni. New orders will show up on your dashboard.'**
  String buyersInYourDistrictCanNow(Object? productName);

  /// No description provided for @buyersInYourDistrictFindYour.
  ///
  /// In en, this message translates to:
  /// **'Buyers in your district find your harvest, with the nearest farms shown first.'**
  String get buyersInYourDistrictFindYour;

  /// No description provided for @buyersMust.
  ///
  /// In en, this message translates to:
  /// **'Buyers must'**
  String get buyersMust;

  /// No description provided for @buyersMustNot.
  ///
  /// In en, this message translates to:
  /// **'Buyers must not'**
  String get buyersMustNot;

  /// No description provided for @buyersNearYou.
  ///
  /// In en, this message translates to:
  /// **'Buyers Near You'**
  String get buyersNearYou;

  /// No description provided for @buyersReserveNowYouFulfilAfter.
  ///
  /// In en, this message translates to:
  /// **'Buyers reserve now; you fulfil after harvest.'**
  String get buyersReserveNowYouFulfilAfter;

  /// No description provided for @buyersSeeThisAtTheTop.
  ///
  /// In en, this message translates to:
  /// **'Buyers see this at the top of your shop. The edges may be trimmed to fit their screen.'**
  String get buyersSeeThisAtTheTop;

  /// No description provided for @buyersWillSeeThePlainBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Buyers will see the plain BagsakAni banner on your shop instead.'**
  String get buyersWillSeeThePlainBagsakani;

  /// No description provided for @by.
  ///
  /// In en, this message translates to:
  /// **'by {seller}'**
  String by(Object? seller);

  /// No description provided for @byCreatingAnAccountOrUsing.
  ///
  /// In en, this message translates to:
  /// **'By creating an account or using BagsakAni, you agree to these Terms and to the other policies on this page.'**
  String get byCreatingAnAccountOrUsing;

  /// No description provided for @callThisShop.
  ///
  /// In en, this message translates to:
  /// **'Call this shop'**
  String get callThisShop;

  /// No description provided for @cameraPermissionIsOffEnableIt.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is off. Enable it in Settings to take a photo.'**
  String get cameraPermissionIsOffEnableIt;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @cancelOrder2.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrder2;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request?'**
  String get cancelRequest;

  /// No description provided for @cancelRequest2.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest2;

  /// No description provided for @cancelSale.
  ///
  /// In en, this message translates to:
  /// **'Cancel sale'**
  String get cancelSale;

  /// No description provided for @cancelThisOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get cancelThisOrder;

  /// No description provided for @cancellationsAndRefunds.
  ///
  /// In en, this message translates to:
  /// **'Cancellations and refunds'**
  String get cancellationsAndRefunds;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @cancelled2.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get cancelled2;

  /// No description provided for @cancelledByTheBuyer.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the buyer'**
  String get cancelledByTheBuyer;

  /// No description provided for @cancellingWithdrawsAnyPendingRequestAnd.
  ///
  /// In en, this message translates to:
  /// **'Cancelling withdraws any pending request and returns the store to Free right away.'**
  String get cancellingWithdrawsAnyPendingRequestAnd;

  /// No description provided for @cannotAddLocation.
  ///
  /// In en, this message translates to:
  /// **'Cannot add location'**
  String get cannotAddLocation;

  /// No description provided for @cannotAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Cannot add product'**
  String get cannotAddProduct;

  /// No description provided for @cannotDownloadReport.
  ///
  /// In en, this message translates to:
  /// **'Cannot download report'**
  String get cannotDownloadReport;

  /// No description provided for @cannotFeatureProduct.
  ///
  /// In en, this message translates to:
  /// **'Cannot feature product'**
  String get cannotFeatureProduct;

  /// No description provided for @cannotPromoteProduct.
  ///
  /// In en, this message translates to:
  /// **'Cannot promote product'**
  String get cannotPromoteProduct;

  /// No description provided for @cannotPublishProduct.
  ///
  /// In en, this message translates to:
  /// **'Cannot publish product'**
  String get cannotPublishProduct;

  /// No description provided for @cannotSaveStoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Cannot save store settings'**
  String get cannotSaveStoreSettings;

  /// No description provided for @cannotScheduleSale.
  ///
  /// In en, this message translates to:
  /// **'Cannot schedule sale'**
  String get cannotScheduleSale;

  /// No description provided for @cannotUpdateProduct.
  ///
  /// In en, this message translates to:
  /// **'Cannot update product'**
  String get cannotUpdateProduct;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart, {count, plural, =1{1 item} other{{count} items}}'**
  String cart(int count);

  /// No description provided for @cart2.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart2;

  /// No description provided for @cartAndOrdersItemsInYour.
  ///
  /// In en, this message translates to:
  /// **'Cart and orders: items in your cart, orders, order status, the chosen payment method, and meet-up, pickup or delivery details.'**
  String get cartAndOrdersItemsInYour;

  /// No description provided for @cartOrder.
  ///
  /// In en, this message translates to:
  /// **'Cart → order'**
  String get cartOrder;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get cashOnDelivery;

  /// No description provided for @cashOnDeliveryIsCurrentlyThe.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery is currently the only payment method for orders.'**
  String get cashOnDeliveryIsCurrentlyThe;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Category name is required.'**
  String get categoryNameIsRequired;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @changeBanner.
  ///
  /// In en, this message translates to:
  /// **'Change banner'**
  String get changeBanner;

  /// No description provided for @changeDocument.
  ///
  /// In en, this message translates to:
  /// **'Change document'**
  String get changeDocument;

  /// No description provided for @changeLocationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Change Location on Map'**
  String get changeLocationOnMap;

  /// No description provided for @changeMeetUpLocation.
  ///
  /// In en, this message translates to:
  /// **'Change Meet-Up Location'**
  String get changeMeetUpLocation;

  /// No description provided for @changeMeetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Change meeting place'**
  String get changeMeetingPlace;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @changeOnMap.
  ///
  /// In en, this message translates to:
  /// **'Change on map'**
  String get changeOnMap;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// No description provided for @changesToTheseTerms.
  ///
  /// In en, this message translates to:
  /// **'Changes to these Terms'**
  String get changesToTheseTerms;

  /// No description provided for @characters.
  ///
  /// In en, this message translates to:
  /// **'{passwordMinLength}–{passwordMaxLength} characters'**
  String characters(Object? passwordMinLength, Object? passwordMaxLength);

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @chatWithSeller.
  ///
  /// In en, this message translates to:
  /// **'Chat with seller'**
  String get chatWithSeller;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @checkMarketPrices.
  ///
  /// In en, this message translates to:
  /// **'Check Market Prices'**
  String get checkMarketPrices;

  /// No description provided for @checkMyId.
  ///
  /// In en, this message translates to:
  /// **'Check my ID'**
  String get checkMyId;

  /// No description provided for @checkMySelfie.
  ///
  /// In en, this message translates to:
  /// **'Check my selfie'**
  String get checkMySelfie;

  /// No description provided for @checkVerification.
  ///
  /// In en, this message translates to:
  /// **'Check verification'**
  String get checkVerification;

  /// No description provided for @checkYourInternetConnectionThenTry.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection, then try again.'**
  String get checkYourInternetConnectionThenTry;

  /// No description provided for @checkYourSpamFolderIfYou.
  ///
  /// In en, this message translates to:
  /// **'Check your spam folder if you don\'t see it.'**
  String get checkYourSpamFolderIfYou;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @checkingProductCondition.
  ///
  /// In en, this message translates to:
  /// **'Checking product condition...'**
  String get checkingProductCondition;

  /// No description provided for @checkingYourId.
  ///
  /// In en, this message translates to:
  /// **'Checking your ID…'**
  String get checkingYourId;

  /// No description provided for @checkingYourSelfie.
  ///
  /// In en, this message translates to:
  /// **'Checking your selfie…'**
  String get checkingYourSelfie;

  /// No description provided for @checkingYourVerification.
  ///
  /// In en, this message translates to:
  /// **'Checking your verification…'**
  String get checkingYourVerification;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @checksTheVisibleFreshnessOfYour.
  ///
  /// In en, this message translates to:
  /// **'Checks the visible freshness of your cover photo.'**
  String get checksTheVisibleFreshnessOfYour;

  /// No description provided for @childSexualAbuseMaterialOrAny.
  ///
  /// In en, this message translates to:
  /// **'Child sexual abuse material or any sexual exploitation involving minors.'**
  String get childSexualAbuseMaterialOrAny;

  /// No description provided for @chooseABannerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a banner photo'**
  String get chooseABannerPhoto;

  /// No description provided for @chooseANewBanner.
  ///
  /// In en, this message translates to:
  /// **'Choose a new banner'**
  String get chooseANewBanner;

  /// No description provided for @chooseANewPasswordFor.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password for'**
  String get chooseANewPasswordFor;

  /// No description provided for @chooseAPasswordDifferentFromThe.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from the current one'**
  String get chooseAPasswordDifferentFromThe;

  /// No description provided for @chooseAValidUnexpiredIdWith.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid, unexpired ID with your photo.'**
  String get chooseAValidUnexpiredIdWith;

  /// No description provided for @chooseClearPhotosOfYourFresh.
  ///
  /// In en, this message translates to:
  /// **'Choose clear photos of your fresh farm harvest ({remaining} more allowed)'**
  String chooseClearPhotosOfYourFresh(Object? remaining);

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @chooseFromGallery2.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery2;

  /// No description provided for @chooseFromPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Photo Gallery'**
  String get chooseFromPhotoGallery;

  /// No description provided for @chooseOnMap.
  ///
  /// In en, this message translates to:
  /// **'Choose on map'**
  String get chooseOnMap;

  /// No description provided for @chooseProOrPremiumPayThrough.
  ///
  /// In en, this message translates to:
  /// **'Choose Pro or Premium, pay through GCash, then submit the GCash reference number, the amount paid and the receipt. This creates a Pending request.'**
  String get chooseProOrPremiumPayThrough;

  /// No description provided for @chooseProductsADiscountAndThe.
  ///
  /// In en, this message translates to:
  /// **'Choose products, a discount, and the start and end time.'**
  String get chooseProductsADiscountAndThe;

  /// No description provided for @chooseScreenshotFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose screenshot from gallery'**
  String get chooseScreenshotFromGallery;

  /// No description provided for @chooseSellerCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose Seller Category'**
  String get chooseSellerCategory;

  /// No description provided for @chooseTheHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Choose the harvest date'**
  String get chooseTheHarvestDate;

  /// No description provided for @chooseTheLanguageForBagsakaniProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for BagsakAni. Product details, reviews and chat messages stay in the language they were written in.'**
  String get chooseTheLanguageForBagsakaniProduct;

  /// No description provided for @chooseTown.
  ///
  /// In en, this message translates to:
  /// **'Choose town'**
  String get chooseTown;

  /// No description provided for @chooseYourId.
  ///
  /// In en, this message translates to:
  /// **'Choose your ID'**
  String get chooseYourId;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearConversation.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get clearConversation;

  /// No description provided for @clearEndDate.
  ///
  /// In en, this message translates to:
  /// **'Clear end date'**
  String get clearEndDate;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @clearSearch2.
  ///
  /// In en, this message translates to:
  /// **'Clear Search'**
  String get clearSearch2;

  /// No description provided for @clearThisConversation.
  ///
  /// In en, this message translates to:
  /// **'Clear this conversation?'**
  String get clearThisConversation;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @closedNow.
  ///
  /// In en, this message translates to:
  /// **'Closed now'**
  String get closedNow;

  /// No description provided for @closes.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get closes;

  /// No description provided for @closes2.
  ///
  /// In en, this message translates to:
  /// **'Closes {format}'**
  String closes2(Object? format);

  /// No description provided for @closingTime.
  ///
  /// In en, this message translates to:
  /// **'Closing Time'**
  String get closingTime;

  /// No description provided for @cloudHostingAndDatabaseProvidersThat.
  ///
  /// In en, this message translates to:
  /// **'Cloud hosting and database providers that run BagsakAni\'s servers.'**
  String get cloudHostingAndDatabaseProvidersThat;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @colourEGRed.
  ///
  /// In en, this message translates to:
  /// **'Colour (e.g. Red)'**
  String get colourEGRed;

  /// No description provided for @commonQuestions.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get commonQuestions;

  /// No description provided for @communicateRespectfullyWithSellers.
  ///
  /// In en, this message translates to:
  /// **'Communicate respectfully with sellers.'**
  String get communicateRespectfullyWithSellers;

  /// No description provided for @completeTheTransaction.
  ///
  /// In en, this message translates to:
  /// **'Complete the transaction.'**
  String get completeTheTransaction;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {confidence}%'**
  String confidence(Object? confidence);

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @confirmNewPassword2.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword2;

  /// No description provided for @confirmShopLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm pickup point'**
  String get confirmShopLocation;

  /// No description provided for @confirmStore.
  ///
  /// In en, this message translates to:
  /// **'Confirm Store'**
  String get confirmStore;

  /// No description provided for @confirmedByABagsakaniAdminAfter.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by a BagsakAni admin after reviewing your checks.'**
  String get confirmedByABagsakaniAdminAfter;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @contactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get contactNumber;

  /// No description provided for @contactNumber2.
  ///
  /// In en, this message translates to:
  /// **'Contact Number'**
  String get contactNumber2;

  /// No description provided for @contactNumberIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Contact number is required'**
  String get contactNumberIsRequired;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// No description provided for @contactSupport2.
  ///
  /// In en, this message translates to:
  /// **'Contact & Support'**
  String get contactSupport2;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShopping;

  /// No description provided for @continueToSelfie.
  ///
  /// In en, this message translates to:
  /// **'Continue to selfie'**
  String get continueToSelfie;

  /// No description provided for @continueVerification.
  ///
  /// In en, this message translates to:
  /// **'Continue verification'**
  String get continueVerification;

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @conversationHistory.
  ///
  /// In en, this message translates to:
  /// **'Conversation history'**
  String get conversationHistory;

  /// No description provided for @conversationName.
  ///
  /// In en, this message translates to:
  /// **'Conversation name'**
  String get conversationName;

  /// No description provided for @conversationOptions.
  ///
  /// In en, this message translates to:
  /// **'Conversation options'**
  String get conversationOptions;

  /// No description provided for @conversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversations;

  /// No description provided for @coopsRegisteredShops.
  ///
  /// In en, this message translates to:
  /// **'Coops & registered shops'**
  String get coopsRegisteredShops;

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @coordinates2.
  ///
  /// In en, this message translates to:
  /// **'Coordinates: {formattedCoordinates}'**
  String coordinates2(Object? formattedCoordinates);

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'{label} copied.'**
  String copied(Object? label);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy {label}'**
  String copy(Object? label);

  /// No description provided for @copyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy {provider} Number'**
  String copyNumber(Object? provider);

  /// No description provided for @copyYourGcashReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy your GCash reference number.'**
  String get copyYourGcashReferenceNumber;

  /// No description provided for @corn.
  ///
  /// In en, this message translates to:
  /// **'Corn'**
  String get corn;

  /// No description provided for @correctingYourDataAndDeletingYour.
  ///
  /// In en, this message translates to:
  /// **'Correcting your data and deleting your account.'**
  String get correctingYourDataAndDeletingYour;

  /// No description provided for @correctingYourInformation.
  ///
  /// In en, this message translates to:
  /// **'Correcting your information'**
  String get correctingYourInformation;

  /// No description provided for @couldNotAccessSelectedImage.
  ///
  /// In en, this message translates to:
  /// **'Could not access selected image.'**
  String get couldNotAccessSelectedImage;

  /// No description provided for @couldNotAddTheseItemsTo.
  ///
  /// In en, this message translates to:
  /// **'Could not add these items to your cart. Please try again.'**
  String get couldNotAddTheseItemsTo;

  /// No description provided for @couldNotAddThisCategoryPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not add this category. Please try again.'**
  String get couldNotAddThisCategoryPlease;

  /// No description provided for @couldNotAddThisItemTo.
  ///
  /// In en, this message translates to:
  /// **'Could not add this item to your cart.'**
  String get couldNotAddThisItemTo;

  /// No description provided for @couldNotAddToCartPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not add to cart. Please try again.'**
  String get couldNotAddToCartPlease;

  /// No description provided for @couldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'{name} could not be read.'**
  String couldNotBeRead(Object? name);

  /// No description provided for @couldNotCancelTheOrderPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel the order. Please try again.'**
  String get couldNotCancelTheOrderPlease;

  /// No description provided for @couldNotCancelTheRequestPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel the request. Please try again.'**
  String get couldNotCancelTheRequestPlease;

  /// No description provided for @couldNotCompleteSignInPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not complete sign-in. Please try again.'**
  String get couldNotCompleteSignInPlease;

  /// No description provided for @couldNotCompleteSignInPlease2.
  ///
  /// In en, this message translates to:
  /// **'Could not complete sign-in. Please log in.'**
  String get couldNotCompleteSignInPlease2;

  /// No description provided for @couldNotConfirmYourPasswordPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your password. Please try again.'**
  String get couldNotConfirmYourPasswordPlease;

  /// No description provided for @couldNotCreateYourAccountPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not create your account. Please try again.'**
  String get couldNotCreateYourAccountPlease;

  /// No description provided for @couldNotDeletePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Please try again.'**
  String get couldNotDeletePleaseTryAgain;

  /// No description provided for @couldNotEndBagsakPresyoCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not end Bagsak Presyo. Check your connection and try again.'**
  String get couldNotEndBagsakPresyoCheck;

  /// No description provided for @couldNotEndTheOfferPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not end the offer. Please try again.'**
  String get couldNotEndTheOfferPlease;

  /// No description provided for @couldNotFindTheAddressFor.
  ///
  /// In en, this message translates to:
  /// **'Could not find the address for this location.'**
  String get couldNotFindTheAddressFor;

  /// No description provided for @couldNotFollowPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not follow. Please try again.'**
  String get couldNotFollowPleaseTryAgain;

  /// No description provided for @couldNotGetYourCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not get your current location. Please select your location manually on the map.'**
  String get couldNotGetYourCurrentLocation;

  /// No description provided for @couldNotGetYourGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not get your GPS location. Turn on location, or choose your town below.'**
  String get couldNotGetYourGpsLocation;

  /// No description provided for @couldNotGetYourLocationChoose.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location. Choose your town below instead.'**
  String get couldNotGetYourLocationChoose;

  /// No description provided for @couldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load {title}'**
  String couldNotLoad(Object? title);

  /// No description provided for @couldNotLoadMoreProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not load more products.'**
  String get couldNotLoadMoreProducts;

  /// No description provided for @couldNotLoadMoreTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not load more. Try again'**
  String get couldNotLoadMoreTryAgain;

  /// No description provided for @couldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications'**
  String get couldNotLoadNotifications;

  /// No description provided for @couldNotLoadOrders.
  ///
  /// In en, this message translates to:
  /// **'Could not load orders.'**
  String get couldNotLoadOrders;

  /// No description provided for @couldNotLoadProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not load products'**
  String get couldNotLoadProducts;

  /// No description provided for @couldNotLoadReviews.
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews.'**
  String get couldNotLoadReviews;

  /// No description provided for @couldNotLoadReviews2.
  ///
  /// In en, this message translates to:
  /// **'Could not load reviews'**
  String get couldNotLoadReviews2;

  /// No description provided for @couldNotLoadStores.
  ///
  /// In en, this message translates to:
  /// **'Could not load stores'**
  String get couldNotLoadStores;

  /// No description provided for @couldNotLoadStoresPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'Could not load stores. Please try again.'**
  String get couldNotLoadStoresPleaseTry;

  /// No description provided for @couldNotLoadTheGcashPayment.
  ///
  /// In en, this message translates to:
  /// **'Could not load the GCash payment details. Please try again.'**
  String get couldNotLoadTheGcashPayment;

  /// No description provided for @couldNotLoadThisOrderPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not load this order. Please try again.'**
  String get couldNotLoadThisOrderPlease;

  /// No description provided for @couldNotLoadThisProduct.
  ///
  /// In en, this message translates to:
  /// **'Could not load this product'**
  String get couldNotLoadThisProduct;

  /// No description provided for @couldNotLoadThisShop.
  ///
  /// In en, this message translates to:
  /// **'Could not load this shop'**
  String get couldNotLoadThisShop;

  /// No description provided for @couldNotLoadYourAddresses.
  ///
  /// In en, this message translates to:
  /// **'Could not load your addresses'**
  String get couldNotLoadYourAddresses;

  /// No description provided for @couldNotLoadYourApplication.
  ///
  /// In en, this message translates to:
  /// **'Could not load your application.'**
  String get couldNotLoadYourApplication;

  /// No description provided for @couldNotLoadYourCart.
  ///
  /// In en, this message translates to:
  /// **'Could not load your cart'**
  String get couldNotLoadYourCart;

  /// No description provided for @couldNotLoadYourChats.
  ///
  /// In en, this message translates to:
  /// **'Could not load your chats.'**
  String get couldNotLoadYourChats;

  /// No description provided for @couldNotLoadYourChats2.
  ///
  /// In en, this message translates to:
  /// **'Could not load your chats'**
  String get couldNotLoadYourChats2;

  /// No description provided for @couldNotLoadYourMeetUp.
  ///
  /// In en, this message translates to:
  /// **'Could not load your meet-up location. Check your connection.'**
  String get couldNotLoadYourMeetUp;

  /// No description provided for @couldNotLoadYourOrders.
  ///
  /// In en, this message translates to:
  /// **'Could not load your orders'**
  String get couldNotLoadYourOrders;

  /// No description provided for @couldNotLoadYourProducts.
  ///
  /// In en, this message translates to:
  /// **'Could not load your products'**
  String get couldNotLoadYourProducts;

  /// No description provided for @couldNotLoadYourProductsCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not load your products. Check your connection and try again.'**
  String get couldNotLoadYourProductsCheck;

  /// No description provided for @couldNotLoadYourReviews.
  ///
  /// In en, this message translates to:
  /// **'Could not load your reviews.'**
  String get couldNotLoadYourReviews;

  /// No description provided for @couldNotLoadYourReviews2.
  ///
  /// In en, this message translates to:
  /// **'Could not load your reviews'**
  String get couldNotLoadYourReviews2;

  /// No description provided for @couldNotLoadYourReviewsPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not load your reviews. Please try again.'**
  String get couldNotLoadYourReviewsPlease;

  /// No description provided for @couldNotLoadYourScheduledSales.
  ///
  /// In en, this message translates to:
  /// **'Could not load your scheduled sales'**
  String get couldNotLoadYourScheduledSales;

  /// No description provided for @couldNotLoadYourShop.
  ///
  /// In en, this message translates to:
  /// **'Could not load your shop'**
  String get couldNotLoadYourShop;

  /// No description provided for @couldNotLoadYourShopLocations.
  ///
  /// In en, this message translates to:
  /// **'Could not load your shop locations'**
  String get couldNotLoadYourShopLocations;

  /// No description provided for @couldNotLoadYourStoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not load your store settings'**
  String get couldNotLoadYourStoreSettings;

  /// No description provided for @couldNotLoadYourSubscription.
  ///
  /// In en, this message translates to:
  /// **'Could not load your subscription.'**
  String get couldNotLoadYourSubscription;

  /// No description provided for @couldNotLoadYourSubscriptionPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not load your subscription. Please try again.'**
  String get couldNotLoadYourSubscriptionPlease;

  /// No description provided for @couldNotLoadYourVerification.
  ///
  /// In en, this message translates to:
  /// **'Could not load your verification'**
  String get couldNotLoadYourVerification;

  /// No description provided for @couldNotLogIn.
  ///
  /// In en, this message translates to:
  /// **'Could not log in'**
  String get couldNotLogIn;

  /// No description provided for @couldNotLogInCheckYour.
  ///
  /// In en, this message translates to:
  /// **'Could not log in. Check your internet and try again.'**
  String get couldNotLogInCheckYour;

  /// No description provided for @couldNotLookUpTheAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not look up the address for this location.'**
  String get couldNotLookUpTheAddress;

  /// No description provided for @couldNotOpenAnAppFor.
  ///
  /// In en, this message translates to:
  /// **'Could not open an app for this. Tap Copy instead.'**
  String get couldNotOpenAnAppFor;

  /// No description provided for @couldNotOpenTheCameraPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera. Please try again.'**
  String get couldNotOpenTheCameraPlease;

  /// No description provided for @couldNotOpenTheChat.
  ///
  /// In en, this message translates to:
  /// **'Could not open the chat'**
  String get couldNotOpenTheChat;

  /// No description provided for @couldNotOpenThePhoneApp.
  ///
  /// In en, this message translates to:
  /// **'Could not open the phone app.'**
  String get couldNotOpenThePhoneApp;

  /// No description provided for @callTheFarmer.
  ///
  /// In en, this message translates to:
  /// **'Call the farmer'**
  String get callTheFarmer;

  /// No description provided for @couldNotOpenThisOrderPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not open this order. Please try again.'**
  String get couldNotOpenThisOrderPlease;

  /// No description provided for @couldNotOpenYourCameraOr.
  ///
  /// In en, this message translates to:
  /// **'Could not open your camera or photos. Please try again.'**
  String get couldNotOpenYourCameraOr;

  /// No description provided for @couldNotOpenYourPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Could not open your photo gallery. Please try again.'**
  String get couldNotOpenYourPhotoGallery;

  /// No description provided for @couldNotOpenYourPhotosPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not open your photos. Please try again.'**
  String get couldNotOpenYourPhotosPlease;

  /// No description provided for @couldNotOpenYourShopPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not open your shop. Please try again.'**
  String get couldNotOpenYourShopPlease;

  /// No description provided for @couldNotRefreshTheOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh the order.'**
  String get couldNotRefreshTheOrder;

  /// No description provided for @couldNotRemoveBanner.
  ///
  /// In en, this message translates to:
  /// **'Could not remove banner'**
  String get couldNotRemoveBanner;

  /// No description provided for @couldNotRemoveYourPhotoPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not remove your photo. Please try again.'**
  String get couldNotRemoveYourPhotoPlease;

  /// No description provided for @couldNotRenameThisConversationPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not rename this conversation. Please try again.'**
  String get couldNotRenameThisConversationPlease;

  /// No description provided for @couldNotSaveBanner.
  ///
  /// In en, this message translates to:
  /// **'Could not save banner'**
  String get couldNotSaveBanner;

  /// No description provided for @couldNotSavePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get couldNotSavePleaseTryAgain;

  /// No description provided for @couldNotSaveTheAddressPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not save the address. Please try again.'**
  String get couldNotSaveTheAddressPlease;

  /// No description provided for @couldNotSaveTheMeetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Could not save the meeting place. Check your connection and try again.'**
  String get couldNotSaveTheMeetingPlace;

  /// No description provided for @couldNotSaveYourProfileCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Check your connection and try again.'**
  String get couldNotSaveYourProfileCheck;

  /// No description provided for @couldNotSaveYourShopProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not save your shop profile. Check your connection and try again.'**
  String get couldNotSaveYourShopProfile;

  /// No description provided for @couldNotSearchForThatAddress.
  ///
  /// In en, this message translates to:
  /// **'Could not search for that address right now.'**
  String get couldNotSearchForThatAddress;

  /// No description provided for @couldNotSendYourApplicationCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not send your application. Check your connection and try again.'**
  String get couldNotSendYourApplicationCheck;

  /// No description provided for @couldNotSendYourPaymentPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not send your payment. Please try again.'**
  String get couldNotSendYourPaymentPlease;

  /// No description provided for @couldNotSendYourPlanRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not send your plan request. Please try again.'**
  String get couldNotSendYourPlanRequest;

  /// No description provided for @couldNotSendYourRequestPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not send your request. Please try again.'**
  String get couldNotSendYourRequestPlease;

  /// No description provided for @couldNotStartConversationPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'Could not start conversation. Please try again.'**
  String get couldNotStartConversationPleaseTry;

  /// No description provided for @couldNotSwitchToTheFree.
  ///
  /// In en, this message translates to:
  /// **'Could not switch to the Free plan. Check your connection and try again.'**
  String get couldNotSwitchToTheFree;

  /// No description provided for @couldNotTurnOnBagsakPresyo.
  ///
  /// In en, this message translates to:
  /// **'Could not turn on Bagsak Presyo. Check your connection and try again.'**
  String get couldNotTurnOnBagsakPresyo;

  /// No description provided for @couldNotUnfollowPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not unfollow. Please try again.'**
  String get couldNotUnfollowPleaseTryAgain;

  /// No description provided for @couldNotUpdateTheOrderPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not update the order. Please try again.'**
  String get couldNotUpdateTheOrderPlease;

  /// No description provided for @couldNotUpdateThisOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not update this order.'**
  String get couldNotUpdateThisOrder;

  /// No description provided for @couldNotUpdateYourCartCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not update your cart. Check your connection and try again.'**
  String get couldNotUpdateYourCartCheck;

  /// No description provided for @couldNotUploadYourPhotoPlease.
  ///
  /// In en, this message translates to:
  /// **'Could not upload your photo. Please try again.'**
  String get couldNotUploadYourPhotoPlease;

  /// No description provided for @couldnTLoadYourConversations.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your conversations'**
  String get couldnTLoadYourConversations;

  /// No description provided for @couldnTOpenThisConversation.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this conversation'**
  String get couldnTOpenThisConversation;

  /// No description provided for @couldnTRefreshShowingProductsFrom.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing products from your last visit — pull down to try again.'**
  String get couldnTRefreshShowingProductsFrom;

  /// No description provided for @counterfeitFakeOrUnauthorizedBrandedProducts.
  ///
  /// In en, this message translates to:
  /// **'Counterfeit, fake, or unauthorized branded products.'**
  String get counterfeitFakeOrUnauthorizedBrandedProducts;

  /// No description provided for @cover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get cover;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover Photo'**
  String get coverPhoto;

  /// No description provided for @coverPhotoSelected.
  ///
  /// In en, this message translates to:
  /// **'Cover photo selected'**
  String get coverPhotoSelected;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createFakeOrdersOrManipulateRatings.
  ///
  /// In en, this message translates to:
  /// **'Create fake orders, or manipulate ratings or reviews.'**
  String get createFakeOrdersOrManipulateRatings;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlan;

  /// No description provided for @currentPlan2.
  ///
  /// In en, this message translates to:
  /// **'Current Plan'**
  String get currentPlan2;

  /// No description provided for @customUnit.
  ///
  /// In en, this message translates to:
  /// **'+ Custom Unit'**
  String get customUnit;

  /// No description provided for @customUnit2.
  ///
  /// In en, this message translates to:
  /// **'Custom Unit'**
  String get customUnit2;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @dataProtectionOfficerPrivacyContact.
  ///
  /// In en, this message translates to:
  /// **'Data Protection Officer / Privacy Contact'**
  String get dataProtectionOfficerPrivacyContact;

  /// No description provided for @dataRetention.
  ///
  /// In en, this message translates to:
  /// **'Data retention'**
  String get dataRetention;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'FRI'**
  String get dayFri;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'MON'**
  String get dayMon;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'SAT'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'SUN'**
  String get daySun;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'THU'**
  String get dayThu;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'TUE'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'WED'**
  String get dayWed;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{durationDays} days'**
  String days(Object? durationDays);

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @decreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get decreaseQuantity;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @deleteThisConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete this conversation?'**
  String get deleteThisConversation;

  /// No description provided for @deleteThisProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete this product?'**
  String get deleteThisProduct;

  /// No description provided for @deleteYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteYourAccount;

  /// No description provided for @deletingYourAccountIsPermanentIt.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account is permanent. It cannot be undone and the account cannot be recovered.'**
  String get deletingYourAccountIsPermanentIt;

  /// No description provided for @deletionIsPermanentAndCannotBe.
  ///
  /// In en, this message translates to:
  /// **'Deletion is permanent and cannot be undone.'**
  String get deletionIsPermanentAndCannotBe;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get deliveryAddress;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get deliveryFee;

  /// No description provided for @deliveryFeeIsAddedAtCheckout.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee is added at checkout'**
  String get deliveryFeeIsAddedAtCheckout;

  /// No description provided for @deliveryIsNotAvailableFromPlease.
  ///
  /// In en, this message translates to:
  /// **'Delivery is not available from {items}. Please choose meet up or pick up.'**
  String deliveryIsNotAvailableFromPlease(Object? items);

  /// No description provided for @deliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Delivery Location'**
  String get deliveryLocation;

  /// No description provided for @deliveryNotesShownToBuyers.
  ///
  /// In en, this message translates to:
  /// **'Delivery notes shown to buyers'**
  String get deliveryNotesShownToBuyers;

  /// No description provided for @deliveryOff.
  ///
  /// In en, this message translates to:
  /// **'Delivery off'**
  String get deliveryOff;

  /// No description provided for @deliveryOn.
  ///
  /// In en, this message translates to:
  /// **'Delivery on'**
  String get deliveryOn;

  /// No description provided for @deliveryPickupAndMeetUp.
  ///
  /// In en, this message translates to:
  /// **'Delivery, pickup and meet-up'**
  String get deliveryPickupAndMeetUp;

  /// No description provided for @describeYourProduct.
  ///
  /// In en, this message translates to:
  /// **'Describe your product...'**
  String get describeYourProduct;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @detectedProduct.
  ///
  /// In en, this message translates to:
  /// **'Detected product: {detectedProduct}'**
  String detectedProduct(Object? detectedProduct);

  /// No description provided for @deviceAndNotificationsAPushNotification.
  ///
  /// In en, this message translates to:
  /// **'Device and notifications: a push-notification token for your device and your notification preferences.'**
  String get deviceAndNotificationsAPushNotification;

  /// No description provided for @deviceLocationIsRequestedOnlyWhen.
  ///
  /// In en, this message translates to:
  /// **'Device location is requested only when you open a feature that needs it, and only while the app is in use.'**
  String get deviceLocationIsRequestedOnlyWhen;

  /// No description provided for @didYouReceiveYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Did you receive your order?'**
  String get didYouReceiveYourOrder;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @discardThisProduct.
  ///
  /// In en, this message translates to:
  /// **'Discard this product?'**
  String get discardThisProduct;

  /// No description provided for @discardYourChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get discardYourChanges;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount (%)'**
  String get discount;

  /// No description provided for @discoverBagsakaniStoresNearYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Discover BagsakAni stores near your location and find sellers closer to you.'**
  String get discoverBagsakaniStoresNearYourLocation;

  /// No description provided for @distanceFromStores.
  ///
  /// In en, this message translates to:
  /// **'Distance from stores'**
  String get distanceFromStores;

  /// No description provided for @distanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Distance unavailable'**
  String get distanceUnavailable;

  /// No description provided for @doNotRelyOnlyOnAn.
  ///
  /// In en, this message translates to:
  /// **'Do not rely only on an AI result for health or food-safety decisions.'**
  String get doNotRelyOnlyOnAn;

  /// No description provided for @documentAttached.
  ///
  /// In en, this message translates to:
  /// **'Document Attached'**
  String get documentAttached;

  /// No description provided for @documentNumberIsRequiredForVerification.
  ///
  /// In en, this message translates to:
  /// **'Document number is required for verification'**
  String get documentNumberIsRequiredForVerification;

  /// No description provided for @doesNotContainYourEmailName.
  ///
  /// In en, this message translates to:
  /// **'Does not contain your email name'**
  String get doesNotContainYourEmailName;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @downloadCsv.
  ///
  /// In en, this message translates to:
  /// **'Download CSV'**
  String get downloadCsv;

  /// No description provided for @downloadYourSalesForAnyDate.
  ///
  /// In en, this message translates to:
  /// **'Download your sales for any date range.'**
  String get downloadYourSalesForAnyDate;

  /// No description provided for @downloadableSalesReport.
  ///
  /// In en, this message translates to:
  /// **'Downloadable sales report'**
  String get downloadableSalesReport;

  /// No description provided for @downloadableSalesReports.
  ///
  /// In en, this message translates to:
  /// **'Downloadable sales reports'**
  String get downloadableSalesReports;

  /// No description provided for @downloadableSalesReportsAreAvailableOn.
  ///
  /// In en, this message translates to:
  /// **'Downloadable sales reports are available on BagsakAni Premium.'**
  String get downloadableSalesReportsAreAvailableOn;

  /// No description provided for @dropOffSpotOnTheMap.
  ///
  /// In en, this message translates to:
  /// **'Drop-off spot on the map'**
  String get dropOffSpotOnTheMap;

  /// No description provided for @dtiPermit.
  ///
  /// In en, this message translates to:
  /// **'DTI / Permit'**
  String get dtiPermit;

  /// No description provided for @dtiSecPermitNumber.
  ///
  /// In en, this message translates to:
  /// **'DTI / SEC / Permit Number'**
  String get dtiSecPermitNumber;

  /// No description provided for @dtiSecRegistration.
  ///
  /// In en, this message translates to:
  /// **'DTI / SEC registration'**
  String get dtiSecRegistration;

  /// No description provided for @eG10At9050.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10+ at ₱90, 50+ at ₱80. The standard price applies below the first tier.'**
  String get eG10At9050;

  /// No description provided for @eGBarotacNuevoIloilo.
  ///
  /// In en, this message translates to:
  /// **'e.g. Barotac Nuevo, Iloilo'**
  String get eGBarotacNuevoIloilo;

  /// No description provided for @eGBlueGateBesideThe.
  ///
  /// In en, this message translates to:
  /// **'e.g. Blue gate beside the sari-sari store'**
  String get eGBlueGateBesideThe;

  /// No description provided for @eGBrgyPoblacionDingleIloilo.
  ///
  /// In en, this message translates to:
  /// **'e.g. Brgy. Poblacion, Dingle, Iloilo'**
  String get eGBrgyPoblacionDingleIloilo;

  /// No description provided for @eGCrate.
  ///
  /// In en, this message translates to:
  /// **'e.g. crate'**
  String get eGCrate;

  /// No description provided for @eGDingleFarmersCooperative.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dingle Farmers Cooperative'**
  String get eGDingleFarmersCooperative;

  /// No description provided for @eGDtiBn2026Xxxx.
  ///
  /// In en, this message translates to:
  /// **'e.g. DTI-BN-2026-XXXX or Business Permit No.'**
  String get eGDtiBn2026Xxxx;

  /// No description provided for @eGGreenHarvestFarm.
  ///
  /// In en, this message translates to:
  /// **'e.g. Green Harvest Farm'**
  String get eGGreenHarvestFarm;

  /// No description provided for @eGHandmadeAccessories.
  ///
  /// In en, this message translates to:
  /// **'e.g. Handmade Accessories'**
  String get eGHandmadeAccessories;

  /// No description provided for @eGJuanDelaCruz.
  ///
  /// In en, this message translates to:
  /// **'e.g. Juan dela Cruz'**
  String get eGJuanDelaCruz;

  /// No description provided for @eGKgSakoTali.
  ///
  /// In en, this message translates to:
  /// **'e.g. kg, sako, tali'**
  String get eGKgSakoTali;

  /// No description provided for @eGMangRamonSFarm.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mang Ramon\'s Farm'**
  String get eGMangRamonSFarm;

  /// No description provided for @eGMarioEmailCom.
  ///
  /// In en, this message translates to:
  /// **'e.g. mario@email.com'**
  String get eGMarioEmailCom;

  /// No description provided for @eGNativeTomatoes.
  ///
  /// In en, this message translates to:
  /// **'e.g. Native tomatoes'**
  String get eGNativeTomatoes;

  /// No description provided for @eGOrganicTomatoes.
  ///
  /// In en, this message translates to:
  /// **'e.g. Organic Tomatoes'**
  String get eGOrganicTomatoes;

  /// No description provided for @eGOverflowingSupplyNearExpiry.
  ///
  /// In en, this message translates to:
  /// **'e.g., Overflowing Supply, Near Expiry'**
  String get eGOverflowingSupplyNearExpiry;

  /// No description provided for @eGPoblacionBarotacNuevoIloilo.
  ///
  /// In en, this message translates to:
  /// **'e.g. Poblacion, Barotac Nuevo, Iloilo'**
  String get eGPoblacionBarotacNuevoIloilo;

  /// No description provided for @eGRsbsa1411Xxxx.
  ///
  /// In en, this message translates to:
  /// **'e.g. RSBSA-14-11-XXXX or Valid ID No.'**
  String get eGRsbsa1411Xxxx;

  /// No description provided for @eGSohoton.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sohoton'**
  String get eGSohoton;

  /// No description provided for @eGTheNameOfYour.
  ///
  /// In en, this message translates to:
  /// **'e.g. the name of your farm or purok'**
  String get eGTheNameOfYour;

  /// No description provided for @eGVegetables.
  ///
  /// In en, this message translates to:
  /// **'e.g. Vegetables'**
  String get eGVegetables;

  /// No description provided for @eGVeryFreshAndThe.
  ///
  /// In en, this message translates to:
  /// **'e.g. Very fresh, and the seller was kind.'**
  String get eGVeryFreshAndThe;

  /// No description provided for @each.
  ///
  /// In en, this message translates to:
  /// **'{unitPrice} each'**
  String each(Object? unitPrice);

  /// No description provided for @eachBulkTierNeedsAMinimum.
  ///
  /// In en, this message translates to:
  /// **'Each bulk tier needs a minimum quantity above 1 and a price.'**
  String get eachBulkTierNeedsAMinimum;

  /// No description provided for @eachOrderUsesOneOfThree.
  ///
  /// In en, this message translates to:
  /// **'Each order uses one of three methods: Delivery (only when the seller offers it), Store Pickup, or Meet Up with Seller. Buyers and sellers must follow the address, time and place agreed for the order.'**
  String get eachOrderUsesOneOfThree;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editBanner.
  ///
  /// In en, this message translates to:
  /// **'Edit banner'**
  String get editBanner;

  /// No description provided for @editOffer.
  ///
  /// In en, this message translates to:
  /// **'Edit offer'**
  String get editOffer;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @editProfile2.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile2;

  /// No description provided for @editReview.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get editReview;

  /// No description provided for @editShopLocation.
  ///
  /// In en, this message translates to:
  /// **'Change your pickup point'**
  String get editShopLocation;

  /// No description provided for @editShopProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit shop profile'**
  String get editShopProfile;

  /// No description provided for @editStore.
  ///
  /// In en, this message translates to:
  /// **'Edit Store'**
  String get editStore;

  /// No description provided for @editYourNamePhoneNumberAnd.
  ///
  /// In en, this message translates to:
  /// **'Edit your name, phone number and photo with Edit profile.'**
  String get editYourNamePhoneNumberAnd;

  /// No description provided for @effectiveDate.
  ///
  /// In en, this message translates to:
  /// **'Effective date: {effectiveDate}'**
  String effectiveDate(Object? effectiveDate);

  /// No description provided for @effectiveDateLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Effective date: {effectiveDate}  ·  Last updated: {lastUpdated}'**
  String effectiveDateLastUpdated(Object? effectiveDate, Object? lastUpdated);

  /// No description provided for @eligibility.
  ///
  /// In en, this message translates to:
  /// **'Eligibility'**
  String get eligibility;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @emailAddressIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Email address is required'**
  String get emailAddressIsRequired;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Email already registered'**
  String get emailAlreadyRegistered;

  /// No description provided for @emailPassword.
  ///
  /// In en, this message translates to:
  /// **'Email & Password'**
  String get emailPassword;

  /// No description provided for @emailVerification.
  ///
  /// In en, this message translates to:
  /// **'Email verification'**
  String get emailVerification;

  /// No description provided for @emailVerifiedWelcomeToBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Email verified. Welcome to BagsakAni!'**
  String get emailVerifiedWelcomeToBagsakani;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @endOffer.
  ///
  /// In en, this message translates to:
  /// **'End Offer'**
  String get endOffer;

  /// No description provided for @endOffer2.
  ///
  /// In en, this message translates to:
  /// **'End offer'**
  String get endOffer2;

  /// No description provided for @endThisBagsakPresyoOffer.
  ///
  /// In en, this message translates to:
  /// **'End this Bagsak Presyo offer?'**
  String get endThisBagsakPresyoOffer;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends {month} {day}, {hour}:{min} {ampm}'**
  String ends(
    Object? month,
    Object? day,
    Object? hour,
    Object? min,
    Object? ampm,
  );

  /// No description provided for @ends2.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends2;

  /// No description provided for @enforcement.
  ///
  /// In en, this message translates to:
  /// **'Enforcement'**
  String get enforcement;

  /// No description provided for @enterANameForYourNew.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for your new product category.'**
  String get enterANameForYourNew;

  /// No description provided for @enterAValidDateAsYyyy.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid date as YYYY-MM-DD'**
  String get enterAValidDateAsYyyy;

  /// No description provided for @enterAValidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get enterAValidEmailAddress;

  /// No description provided for @enterAValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get enterAValidPrice;

  /// No description provided for @enterAValidPriceForOption.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price for option {i}, or leave it blank.'**
  String enterAValidPriceForOption(Object? i);

  /// No description provided for @enterAValidStockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid stock quantity'**
  String get enterAValidStockQuantity;

  /// No description provided for @enterAValidStockQuantityFor.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid stock quantity for option {i}.'**
  String enterAValidStockQuantityFor(Object? i);

  /// No description provided for @enterFarmLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter your pickup point'**
  String get enterFarmLocation;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumber;

  /// No description provided for @enterTheCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get enterTheCode;

  /// No description provided for @enterTheEmailOfYourBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Enter the email of your BagsakAni account. We will send you a 6-digit code to reset your password.'**
  String get enterTheEmailOfYourBagsakani;

  /// No description provided for @enterTheReferenceNumberBelow.
  ///
  /// In en, this message translates to:
  /// **'Enter the reference number below.'**
  String get enterTheReferenceNumberBelow;

  /// No description provided for @enterTheReferenceNumberExactlyAs.
  ///
  /// In en, this message translates to:
  /// **'Enter the reference number exactly as GCash shows it (numbers only).'**
  String get enterTheReferenceNumberExactlyAs;

  /// No description provided for @enterTheUnitOfMeasureFor.
  ///
  /// In en, this message translates to:
  /// **'Enter the unit of measure for this product (e.g. crate, tali, tray).'**
  String get enterTheUnitOfMeasureFor;

  /// No description provided for @enterYourPasswordConfirmThatYou.
  ///
  /// In en, this message translates to:
  /// **'Enter your password, confirm that you understand the deletion is permanent, and tap Delete my account.'**
  String get enterYourPasswordConfirmThatYou;

  /// No description provided for @enterYourPasswordToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get enterYourPasswordToConfirm;

  /// No description provided for @enterYourPaymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter your payment details'**
  String get enterYourPaymentDetails;

  /// No description provided for @enterYourShopAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your shop address'**
  String get enterYourShopAddress;

  /// No description provided for @enterYourShopName.
  ///
  /// In en, this message translates to:
  /// **'Enter your shop name'**
  String get enterYourShopName;

  /// No description provided for @enterYourStoreAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your store address'**
  String get enterYourStoreAddress;

  /// No description provided for @enterYourStoreName.
  ///
  /// In en, this message translates to:
  /// **'Enter your store name'**
  String get enterYourStoreName;

  /// No description provided for @errAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'Your seller account is already verified.'**
  String get errAlreadyVerified;

  /// No description provided for @errBirthDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please create your account with Sign up in the BagsakAni app.'**
  String get errBirthDateRequired;

  /// No description provided for @errCannotConnect.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to BagsakAni. Check your internet connection and try again.'**
  String get errCannotConnect;

  /// No description provided for @errCannotFollowSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot follow your own shop.'**
  String get errCannotFollowSelf;

  /// No description provided for @errCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Please request a new one.'**
  String get errCodeExpired;

  /// No description provided for @errConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm.'**
  String get errConfirmationRequired;

  /// No description provided for @errDocumentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please take a new photo of your ID first.'**
  String get errDocumentRequired;

  /// No description provided for @errEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please log in or use a different email.'**
  String get errEmailAlreadyRegistered;

  /// No description provided for @errEmailDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not send the email right now. Please try again in a few minutes.'**
  String get errEmailDeliveryFailed;

  /// No description provided for @errEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address, then log in again.'**
  String get errEmailNotVerified;

  /// No description provided for @errEmailVerificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address before creating your account.'**
  String get errEmailVerificationRequired;

  /// No description provided for @errFirebaseAccountConflict.
  ///
  /// In en, this message translates to:
  /// **'This account is linked to a different sign-in. Please contact support.'**
  String get errFirebaseAccountConflict;

  /// No description provided for @errFirebaseAuthUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is temporarily unavailable. Please try again shortly.'**
  String get errFirebaseAuthUnavailable;

  /// No description provided for @errIdVerificationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'ID verification is not available right now. Please try again later.'**
  String get errIdVerificationUnavailable;

  /// No description provided for @errImageNotProcessed.
  ///
  /// In en, this message translates to:
  /// **'We could not process this photo. Please retake it and try again.'**
  String get errImageNotProcessed;

  /// No description provided for @errInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not correct. Please check it and try again.'**
  String get errInvalidCode;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get errNetwork;

  /// No description provided for @errNotASeller.
  ///
  /// In en, this message translates to:
  /// **'Seller verification is for seller accounts. Please apply as a seller first.'**
  String get errNotASeller;

  /// No description provided for @errNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Please start the seller verification first.'**
  String get errNotStarted;

  /// No description provided for @errPasswordResetFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not reset your password right now. Please try again in a few minutes.'**
  String get errPasswordResetFailed;

  /// No description provided for @errPhoneNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your mobile number with the code we text you first.'**
  String get errPhoneNotVerified;

  /// No description provided for @errPhotoChanged.
  ///
  /// In en, this message translates to:
  /// **'The product photo changed during the assessment. Please try again.'**
  String get errPhotoChanged;

  /// No description provided for @errProviderTimeout.
  ///
  /// In en, this message translates to:
  /// **'The ID check is taking too long. Please check your connection and try again.'**
  String get errProviderTimeout;

  /// No description provided for @errProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not reach the ID checking service. Please try again in a few minutes.'**
  String get errProviderUnavailable;

  /// No description provided for @errReauthRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password to delete your account.'**
  String get errReauthRequired;

  /// No description provided for @errResendCooldown.
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds} seconds before requesting another code.'**
  String errResendCooldown(Object? seconds);

  /// No description provided for @errResendCooldownShort.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before requesting another code.'**
  String get errResendCooldownShort;

  /// No description provided for @errResetSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'This password reset has expired. Please request a new code.'**
  String get errResetSessionExpired;

  /// No description provided for @errServerSlow.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond. It may be starting up — please try again in a moment.'**
  String get errServerSlow;

  /// No description provided for @errSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get errSessionExpired;

  /// No description provided for @errTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect attempts. Please request a new code.'**
  String get errTooManyAttempts;

  /// No description provided for @errUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Your verification has been submitted and is waiting for review.'**
  String get errUnderReview;

  /// No description provided for @errUnderage.
  ///
  /// In en, this message translates to:
  /// **'You must be at least 18 years old to create a BagsakAni account.'**
  String get errUnderage;

  /// No description provided for @errVerificationBusy.
  ///
  /// In en, this message translates to:
  /// **'We are still checking your last photo. Please wait a moment.'**
  String get errVerificationBusy;

  /// No description provided for @errVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Seller verification was not approved. Please contact BagsakAni support for help.'**
  String get errVerificationRejected;

  /// No description provided for @errWrongStep.
  ///
  /// In en, this message translates to:
  /// **'This step is not available right now. Please continue from where you left off.'**
  String get errWrongStep;

  /// No description provided for @estimatedHarvestAgeAiEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated harvest age (AI estimate): {harvest}'**
  String estimatedHarvestAgeAiEstimate(Object? harvest);

  /// No description provided for @everyDay800AmTo.
  ///
  /// In en, this message translates to:
  /// **'Every day, 8:00 AM to 6:00 PM'**
  String get everyDay800AmTo;

  /// No description provided for @everythingInFreePlus.
  ///
  /// In en, this message translates to:
  /// **'Everything in Free, plus:'**
  String get everythingInFreePlus;

  /// No description provided for @everythingInPro.
  ///
  /// In en, this message translates to:
  /// **'Everything in Pro'**
  String get everythingInPro;

  /// No description provided for @everythingInProPlus.
  ///
  /// In en, this message translates to:
  /// **'Everything in Pro, plus:'**
  String get everythingInProPlus;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @expectedHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Expected harvest date'**
  String get expectedHarvestDate;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get expired;

  /// No description provided for @expiredOn.
  ///
  /// In en, this message translates to:
  /// **'{name} expired on {lastEndDate}'**
  String expiredOn(Object? name, Object? lastEndDate);

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'Expires {expires}'**
  String expires(Object? expires);

  /// No description provided for @expiryRenewalAndCancellation.
  ///
  /// In en, this message translates to:
  /// **'Expiry, renewal and cancellation'**
  String get expiryRenewalAndCancellation;

  /// No description provided for @failedToAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Failed to add product.'**
  String get failedToAddProduct;

  /// No description provided for @failedToLoadConversationMessages.
  ///
  /// In en, this message translates to:
  /// **'Failed to load conversation messages.'**
  String get failedToLoadConversationMessages;

  /// No description provided for @failedToUpdateProduct.
  ///
  /// In en, this message translates to:
  /// **'Failed to update product.'**
  String get failedToUpdateProduct;

  /// No description provided for @fair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get fair;

  /// No description provided for @fairPricing.
  ///
  /// In en, this message translates to:
  /// **'Fair Pricing'**
  String get fairPricing;

  /// No description provided for @fakeGovernmentDocumentsIdsLicensesCertificates.
  ///
  /// In en, this message translates to:
  /// **'Fake government documents, IDs, licenses, certificates, or other fraudulent documents.'**
  String get fakeGovernmentDocumentsIdsLicensesCertificates;

  /// No description provided for @fakeOrCounterfeitProducts.
  ///
  /// In en, this message translates to:
  /// **'Fake or counterfeit products.'**
  String get fakeOrCounterfeitProducts;

  /// No description provided for @farmContactInformation.
  ///
  /// In en, this message translates to:
  /// **'Farm & Contact Information'**
  String get farmContactInformation;

  /// No description provided for @farmLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get farmLocation;

  /// No description provided for @farmLocation2.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get farmLocation2;

  /// No description provided for @farmLocationStoreAddress.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get farmLocationStoreAddress;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm Name'**
  String get farmName;

  /// No description provided for @farmSeller.
  ///
  /// In en, this message translates to:
  /// **'Farm / Seller'**
  String get farmSeller;

  /// No description provided for @farmSellerLocation.
  ///
  /// In en, this message translates to:
  /// **'Farm / Seller Location'**
  String get farmSellerLocation;

  /// No description provided for @farmerSFullName.
  ///
  /// In en, this message translates to:
  /// **'Farmer\'s Full Name'**
  String get farmerSFullName;

  /// No description provided for @farmerVerification.
  ///
  /// In en, this message translates to:
  /// **'Farmer Verification'**
  String get farmerVerification;

  /// No description provided for @farmsPickupPointsAndWarehousesUp.
  ///
  /// In en, this message translates to:
  /// **'Farms, pickup points and warehouses (up to 10).'**
  String get farmsPickupPointsAndWarehousesUp;

  /// No description provided for @fasterStoreDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Faster store discovery'**
  String get fasterStoreDiscovery;

  /// No description provided for @feature.
  ///
  /// In en, this message translates to:
  /// **'Feature {name}?'**
  String feature(Object? name);

  /// No description provided for @feature2.
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get feature2;

  /// No description provided for @featureIt.
  ///
  /// In en, this message translates to:
  /// **'Feature it'**
  String get featureIt;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @featured2.
  ///
  /// In en, this message translates to:
  /// **'Featured{until}'**
  String featured2(Object? until);

  /// No description provided for @featuredProducts.
  ///
  /// In en, this message translates to:
  /// **'Featured products'**
  String get featuredProducts;

  /// No description provided for @featuredThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Featured this month'**
  String get featuredThisMonth;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @fee.
  ///
  /// In en, this message translates to:
  /// **'Fee: {deliveryFee}'**
  String fee(Object? deliveryFee);

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @findFreshProducts.
  ///
  /// In en, this message translates to:
  /// **'Find Fresh Products'**
  String get findFreshProducts;

  /// No description provided for @findItOnTheConfirmationGcash.
  ///
  /// In en, this message translates to:
  /// **'Find it on the confirmation GCash shows after you pay (\"Ref No.\").'**
  String get findItOnTheConfirmationGcash;

  /// No description provided for @findNearbyFarmers.
  ///
  /// In en, this message translates to:
  /// **'Find Nearby Farmers'**
  String get findNearbyFarmers;

  /// No description provided for @findStoresNearYou.
  ///
  /// In en, this message translates to:
  /// **'Find stores near you'**
  String get findStoresNearYou;

  /// No description provided for @findingStores.
  ///
  /// In en, this message translates to:
  /// **'Finding stores...'**
  String get findingStores;

  /// No description provided for @findingTheAddress.
  ///
  /// In en, this message translates to:
  /// **'Finding the address…'**
  String get findingTheAddress;

  /// No description provided for @firearmsAmmunitionExplosivesAndOtherProhibited.
  ///
  /// In en, this message translates to:
  /// **'Firearms, ammunition, explosives, and other prohibited weapons.'**
  String get firearmsAmmunitionExplosivesAndOtherProhibited;

  /// No description provided for @fitTheWholeIdInThe.
  ///
  /// In en, this message translates to:
  /// **'Fit the whole ID in the photo, with all four corners showing.'**
  String get fitTheWholeIdInThe;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @followTheSellerSDeliveryPickup.
  ///
  /// In en, this message translates to:
  /// **'Follow the seller\'s delivery, pickup or meet-up instructions.'**
  String get followTheSellerSDeliveryPickup;

  /// No description provided for @follower.
  ///
  /// In en, this message translates to:
  /// **'Follower'**
  String get follower;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @followers2.
  ///
  /// In en, this message translates to:
  /// **'— followers'**
  String get followers2;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @forAgriculturalProductsSellersMustComply.
  ///
  /// In en, this message translates to:
  /// **'For agricultural products, sellers must comply with applicable Philippine laws and regulations concerning the sale, handling, labeling, and distribution of agricultural goods.'**
  String get forAgriculturalProductsSellersMustComply;

  /// No description provided for @forAnythingYouCannotChangeYourself.
  ///
  /// In en, this message translates to:
  /// **'For anything you cannot change yourself, contact {privacyEmail}.'**
  String forAnythingYouCannotChangeYourself(Object? privacyEmail);

  /// No description provided for @forSellersOnly.
  ///
  /// In en, this message translates to:
  /// **'For sellers only'**
  String get forSellersOnly;

  /// No description provided for @forYourSecurityYouWereSigned.
  ///
  /// In en, this message translates to:
  /// **'For your security, you were signed out on all devices. Log in with your new password.'**
  String get forYourSecurityYouWereSigned;

  /// No description provided for @forever.
  ///
  /// In en, this message translates to:
  /// **'forever'**
  String get forever;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPassword2.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword2;

  /// No description provided for @fraudScamsFakeOrdersOrFake.
  ///
  /// In en, this message translates to:
  /// **'Fraud, scams, fake orders, or fake or manipulated reviews.'**
  String get fraudScamsFakeOrdersOrFake;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get free;

  /// No description provided for @free2.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free2;

  /// No description provided for @freeForever.
  ///
  /// In en, this message translates to:
  /// **'{priceLabel} · free forever'**
  String freeForever(Object? priceLabel);

  /// No description provided for @freeSellersCanAddUpTo.
  ///
  /// In en, this message translates to:
  /// **'Free sellers can add up to 3 photos. Upgrade to Pro for up to 10 photos.'**
  String get freeSellersCanAddUpTo;

  /// No description provided for @freeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free Trial'**
  String get freeTrial;

  /// No description provided for @fresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get fresh;

  /// No description provided for @freshHarvestNearYou.
  ///
  /// In en, this message translates to:
  /// **'Fresh harvest near you'**
  String get freshHarvestNearYou;

  /// No description provided for @freshLooksFreshInThePhoto.
  ///
  /// In en, this message translates to:
  /// **'Fresh — looks fresh in the photo.'**
  String get freshLooksFreshInThePhoto;

  /// No description provided for @freshVerified.
  ///
  /// In en, this message translates to:
  /// **'Fresh & Verified'**
  String get freshVerified;

  /// No description provided for @freshness.
  ///
  /// In en, this message translates to:
  /// **'Freshness'**
  String get freshness;

  /// No description provided for @freshnessAssessment.
  ///
  /// In en, this message translates to:
  /// **'Freshness Assessment'**
  String get freshnessAssessment;

  /// No description provided for @freshnessAssessmentFailed.
  ///
  /// In en, this message translates to:
  /// **'The freshness assessment failed.'**
  String get freshnessAssessmentFailed;

  /// No description provided for @freshnessBadgeSemantics.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% {label}. AI freshness assessment.'**
  String freshnessBadgeSemantics(Object? percentage, Object? label);

  /// No description provided for @freshnessBadgeSemanticsVerified.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% {label}. AI freshness assessment, Fresh and Verified.'**
  String freshnessBadgeSemanticsVerified(Object? percentage, Object? label);

  /// No description provided for @freshnessResult.
  ///
  /// In en, this message translates to:
  /// **'Freshness Result'**
  String get freshnessResult;

  /// No description provided for @freshnessScanInProgress.
  ///
  /// In en, this message translates to:
  /// **'Freshness scan in progress'**
  String get freshnessScanInProgress;

  /// No description provided for @freshnessScore.
  ///
  /// In en, this message translates to:
  /// **'Freshness Score: {score}%'**
  String freshnessScore(Object? score);

  /// No description provided for @fromYou.
  ///
  /// In en, this message translates to:
  /// **'from you'**
  String get fromYou;

  /// No description provided for @fromYourStore.
  ///
  /// In en, this message translates to:
  /// **'{distance} from your store'**
  String fromYourStore(Object? distance);

  /// No description provided for @fromYourStore2.
  ///
  /// In en, this message translates to:
  /// **'from your store'**
  String get fromYourStore2;

  /// No description provided for @frontOfYourId.
  ///
  /// In en, this message translates to:
  /// **'Front of your ID'**
  String get frontOfYourId;

  /// No description provided for @fruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get fruits;

  /// No description provided for @fulfilConfirmedOrdersOrTellThe.
  ///
  /// In en, this message translates to:
  /// **'Fulfil confirmed orders, or tell the buyer promptly through chat if they cannot.'**
  String get fulfilConfirmedOrdersOrTellThe;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @gamblingRelatedGoodsOrIllegalGambling.
  ///
  /// In en, this message translates to:
  /// **'Gambling-related goods or illegal gambling services.'**
  String get gamblingRelatedGoodsOrIllegalGambling;

  /// No description provided for @gcashPaymentMethodRemoved.
  ///
  /// In en, this message translates to:
  /// **'GCash payment method removed'**
  String get gcashPaymentMethodRemoved;

  /// No description provided for @gcashPaymentsArePaused.
  ///
  /// In en, this message translates to:
  /// **'GCash payments are paused'**
  String get gcashPaymentsArePaused;

  /// No description provided for @gcashReceipt.
  ///
  /// In en, this message translates to:
  /// **'GCash receipt'**
  String get gcashReceipt;

  /// No description provided for @gcashReceipt2.
  ///
  /// In en, this message translates to:
  /// **'GCash Receipt *'**
  String get gcashReceipt2;

  /// No description provided for @gcashReference.
  ///
  /// In en, this message translates to:
  /// **'GCash Reference: {reference}'**
  String gcashReference(Object? reference);

  /// No description provided for @gcashReferenceNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'GCash reference number (required)'**
  String get gcashReferenceNumberRequired;

  /// No description provided for @generalFarmingKnowledgeNotBagsakaniData.
  ///
  /// In en, this message translates to:
  /// **'General farming knowledge — not BagsakAni data'**
  String get generalFarmingKnowledgeNotBagsakaniData;

  /// No description provided for @generalInformation.
  ///
  /// In en, this message translates to:
  /// **'General information'**
  String get generalInformation;

  /// No description provided for @generalInformationNotBagsakaniData.
  ///
  /// In en, this message translates to:
  /// **'General information · not BagsakAni data'**
  String get generalInformationNotBagsakaniData;

  /// No description provided for @getItAtTheSellerS.
  ///
  /// In en, this message translates to:
  /// **'Get it at the seller\'s store'**
  String get getItAtTheSellerS;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @giveAccurateShopPickupMeetUp.
  ///
  /// In en, this message translates to:
  /// **'Give accurate shop, pickup, meet-up and delivery information, including the shop\'s map location.'**
  String get giveAccurateShopPickupMeetUp;

  /// No description provided for @giveAnAccurateNamePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Give an accurate name, phone number and delivery address.'**
  String get giveAnAccurateNamePhoneNumber;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @goBackAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Go back and try again.'**
  String get goBackAndTryAgain;

  /// No description provided for @goToLatestMessage.
  ///
  /// In en, this message translates to:
  /// **'Go to latest message'**
  String get goToLatestMessage;

  /// No description provided for @goToSellerMode.
  ///
  /// In en, this message translates to:
  /// **'Go to Seller Mode'**
  String get goToSellerMode;

  /// No description provided for @goesBackToItsRegularPrice.
  ///
  /// In en, this message translates to:
  /// **'{name} goes back to its regular price and nearby buyers stop seeing the deal.'**
  String goesBackToItsRegularPrice(Object? name);

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @googleFirebaseCloudMessagingIsUsed.
  ///
  /// In en, this message translates to:
  /// **'Google Firebase Cloud Messaging is used to deliver push notifications to your device.'**
  String get googleFirebaseCloudMessagingIsUsed;

  /// No description provided for @googleGeminiAiReceivesTheProduct.
  ///
  /// In en, this message translates to:
  /// **'Google (Gemini AI) receives the product photos you submit to the AI Freshness Scanner so they can be analysed.'**
  String get googleGeminiAiReceivesTheProduct;

  /// No description provided for @governingLaw.
  ///
  /// In en, this message translates to:
  /// **'Governing law'**
  String get governingLaw;

  /// No description provided for @governmentIdChecked.
  ///
  /// In en, this message translates to:
  /// **'Government ID checked'**
  String get governmentIdChecked;

  /// No description provided for @governmentIdOwnerConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Government ID owner confirmed'**
  String get governmentIdOwnerConfirmed;

  /// No description provided for @gpsAccuracyAboutM.
  ///
  /// In en, this message translates to:
  /// **'GPS accuracy: about {accuracy} m'**
  String gpsAccuracyAboutM(Object? accuracy);

  /// No description provided for @gpsAccuracyIsLowAboutM.
  ///
  /// In en, this message translates to:
  /// **'GPS accuracy is low (about {accuracy} m). Drag the map so the pin sits on your meeting spot.'**
  String gpsAccuracyIsLowAboutM(Object? accuracy);

  /// No description provided for @gpsIsTurnedOffTurnIt.
  ///
  /// In en, this message translates to:
  /// **'GPS is turned off. Turn it on so your seller can see where you are.'**
  String get gpsIsTurnedOffTurnIt;

  /// No description provided for @harassmentThreatsHateSpeechOrSpam.
  ///
  /// In en, this message translates to:
  /// **'Harassment, threats, hate speech or spam.'**
  String get harassmentThreatsHateSpeechOrSpam;

  /// No description provided for @harassmentThreatsInsultsOrHateSpeech.
  ///
  /// In en, this message translates to:
  /// **'Harassment, threats, insults or hate speech.'**
  String get harassmentThreatsInsultsOrHateSpeech;

  /// No description provided for @harvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest: {date}'**
  String harvest(Object? date);

  /// No description provided for @harvestDate.
  ///
  /// In en, this message translates to:
  /// **'Harvest Date'**
  String get harvestDate;

  /// No description provided for @harvestOnShipsAfterHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest on {expectedHarvestDate}. Ships after harvest.'**
  String harvestOnShipsAfterHarvest(Object? expectedHarvestDate);

  /// No description provided for @harvestPricingOptions.
  ///
  /// In en, this message translates to:
  /// **'Harvest & pricing options'**
  String get harvestPricingOptions;

  /// No description provided for @haveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account?'**
  String get haveAnAccount;

  /// No description provided for @haveOverflowingSupplyOfferItAt.
  ///
  /// In en, this message translates to:
  /// **'Have overflowing supply? Offer it at a discounted price and alert nearby buyers.'**
  String get haveOverflowingSupplyOfferItAt;

  /// No description provided for @haveReadyInCashWhenYou.
  ///
  /// In en, this message translates to:
  /// **'Have {total} ready in cash when you get your order.'**
  String haveReadyInCashWhenYou(Object? total);

  /// No description provided for @haveTheseReady.
  ///
  /// In en, this message translates to:
  /// **'Have these ready'**
  String get haveTheseReady;

  /// No description provided for @hazardousToxicRadioactiveOrOtherwiseDangerously.
  ///
  /// In en, this message translates to:
  /// **'Hazardous, toxic, radioactive, or otherwise dangerously regulated materials.'**
  String get hazardousToxicRadioactiveOrOtherwiseDangerously;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {greetingName}!'**
  String hello(Object? greetingName);

  /// No description provided for @hello2.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get hello2;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @helpNearbyBuyersDiscoverYourStore.
  ///
  /// In en, this message translates to:
  /// **'Help nearby buyers discover your store'**
  String get helpNearbyBuyersDiscoverYourStore;

  /// No description provided for @helpUsingBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Help Using BagsakAni'**
  String get helpUsingBagsakani;

  /// No description provided for @herbsSpices.
  ///
  /// In en, this message translates to:
  /// **'Herbs & Spices'**
  String get herbsSpices;

  /// No description provided for @hiIM.
  ///
  /// In en, this message translates to:
  /// **'Hi! I\'m {shortName} 🌱'**
  String hiIM(Object? shortName);

  /// No description provided for @hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hidden;

  /// No description provided for @hiddenOverPlanLimit.
  ///
  /// In en, this message translates to:
  /// **'Hidden: over plan limit'**
  String get hiddenOverPlanLimit;

  /// No description provided for @hideLocationForm.
  ///
  /// In en, this message translates to:
  /// **'Hide Location Form'**
  String get hideLocationForm;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @hidePasswords.
  ///
  /// In en, this message translates to:
  /// **'Hide passwords'**
  String get hidePasswords;

  /// No description provided for @highlandVegetables.
  ///
  /// In en, this message translates to:
  /// **'Highland Vegetables'**
  String get highlandVegetables;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{h} hours ago'**
  String hoursAgo(Object? h);

  /// No description provided for @houseNoStreetOrPurok.
  ///
  /// In en, this message translates to:
  /// **'House no., street or purok'**
  String get houseNoStreetOrPurok;

  /// No description provided for @howCanIHelpYouToday.
  ///
  /// In en, this message translates to:
  /// **'How can I help you today?'**
  String get howCanIHelpYouToday;

  /// No description provided for @howDoIGetMyOrder.
  ///
  /// In en, this message translates to:
  /// **'How do I get my order?'**
  String get howDoIGetMyOrder;

  /// No description provided for @howDoIPay.
  ///
  /// In en, this message translates to:
  /// **'How do I pay?'**
  String get howDoIPay;

  /// No description provided for @howDoIPayForMy.
  ///
  /// In en, this message translates to:
  /// **'How do I pay for my order?'**
  String get howDoIPayForMy;

  /// No description provided for @howDoIStoreRipeTomatoes.
  ///
  /// In en, this message translates to:
  /// **'How do I store ripe tomatoes?'**
  String get howDoIStoreRipeTomatoes;

  /// No description provided for @howDoITrackMyOrder.
  ///
  /// In en, this message translates to:
  /// **'How do I track my order?'**
  String get howDoITrackMyOrder;

  /// No description provided for @howDoIUseBagsakaniTo.
  ///
  /// In en, this message translates to:
  /// **'How do I use BagsakAni to buy products?'**
  String get howDoIUseBagsakaniTo;

  /// No description provided for @howDoesBagsakPresyoWork.
  ///
  /// In en, this message translates to:
  /// **'How does Bagsak Presyo work?'**
  String get howDoesBagsakPresyoWork;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// No description provided for @howManyFreshnessScansDoI.
  ///
  /// In en, this message translates to:
  /// **'How many freshness scans do I have left?'**
  String get howManyFreshnessScansDoI;

  /// No description provided for @howMuchSurplusSupplyDoYou.
  ///
  /// In en, this message translates to:
  /// **'How much surplus supply do you have?'**
  String get howMuchSurplusSupplyDoYou;

  /// No description provided for @howOrdersAndPlansArePaid.
  ///
  /// In en, this message translates to:
  /// **'How orders and plans are paid.'**
  String get howOrdersAndPlansArePaid;

  /// No description provided for @howToDeleteYourAccount.
  ///
  /// In en, this message translates to:
  /// **'How to delete your account'**
  String get howToDeleteYourAccount;

  /// No description provided for @howToPay.
  ///
  /// In en, this message translates to:
  /// **'How to pay'**
  String get howToPay;

  /// No description provided for @howToReachBagsakani.
  ///
  /// In en, this message translates to:
  /// **'How to reach BagsakAni.'**
  String get howToReachBagsakani;

  /// No description provided for @howWasYourOrder.
  ///
  /// In en, this message translates to:
  /// **'How was your order?'**
  String get howWasYourOrder;

  /// No description provided for @howWeUseIt.
  ///
  /// In en, this message translates to:
  /// **'How we use it'**
  String get howWeUseIt;

  /// No description provided for @howWillYouGetYourOrder.
  ///
  /// In en, this message translates to:
  /// **'How will you get your order?'**
  String get howWillYouGetYourOrder;

  /// No description provided for @howWillYouPay.
  ///
  /// In en, this message translates to:
  /// **'How will you pay?'**
  String get howWillYouPay;

  /// No description provided for @humanOrgansHumanRemainsOrProducts.
  ///
  /// In en, this message translates to:
  /// **'Human organs, human remains, or products involving human exploitation.'**
  String get humanOrgansHumanRemainsOrProducts;

  /// No description provided for @iOfferDelivery.
  ///
  /// In en, this message translates to:
  /// **'I offer delivery'**
  String get iOfferDelivery;

  /// No description provided for @iUnderstandThatMyAccountWill.
  ///
  /// In en, this message translates to:
  /// **'I understand that my account will be deleted permanently.'**
  String get iUnderstandThatMyAccountWill;

  /// No description provided for @iVeVerifiedMyEmail.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified my email'**
  String get iVeVerifiedMyEmail;

  /// No description provided for @iWantTo.
  ///
  /// In en, this message translates to:
  /// **'I want to'**
  String get iWantTo;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @idReceived.
  ///
  /// In en, this message translates to:
  /// **'ID received'**
  String get idReceived;

  /// No description provided for @idRsbsaCertificateNumber.
  ///
  /// In en, this message translates to:
  /// **'ID / RSBSA / Certificate Number'**
  String get idRsbsaCertificateNumber;

  /// No description provided for @idVerificationIsNotAvailableRight.
  ///
  /// In en, this message translates to:
  /// **'ID verification is not available right now'**
  String get idVerificationIsNotAvailableRight;

  /// No description provided for @ifACommissionIsIntroducedIn.
  ///
  /// In en, this message translates to:
  /// **'If a commission is introduced in the future, this policy will be updated before it is charged.'**
  String get ifACommissionIsIntroducedIn;

  /// No description provided for @ifASellerDoesNotResolve.
  ///
  /// In en, this message translates to:
  /// **'If a seller does not resolve a problem, contact BagsakAni support.'**
  String get ifASellerDoesNotResolve;

  /// No description provided for @ifAnAccountExistsForThis.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, a 6-digit code has been sent.'**
  String get ifAnAccountExistsForThis;

  /// No description provided for @ifYouCannotUseTheApp.
  ///
  /// In en, this message translates to:
  /// **'If you cannot use the app, send a request from your registered email address to {privacyEmail}. We may ask you to confirm your identity.'**
  String ifYouCannotUseTheApp(Object? privacyEmail);

  /// No description provided for @ifYouReportAProblemTo.
  ///
  /// In en, this message translates to:
  /// **'If you report a problem to BagsakAni support, the related messages may be reviewed. Accounts that misuse chat may be restricted or suspended.'**
  String get ifYouReportAProblemTo;

  /// No description provided for @illegalActivity.
  ///
  /// In en, this message translates to:
  /// **'Illegal activity.'**
  String get illegalActivity;

  /// No description provided for @illegalDrugsControlledSubstancesAndDrug.
  ///
  /// In en, this message translates to:
  /// **'Illegal drugs, controlled substances, and drug paraphernalia.'**
  String get illegalDrugsControlledSubstancesAndDrug;

  /// No description provided for @illegalPesticidesChemicalsOrAgriculturalSubstances.
  ///
  /// In en, this message translates to:
  /// **'Illegal pesticides, chemicals, or agricultural substances.'**
  String get illegalPesticidesChemicalsOrAgriculturalSubstances;

  /// No description provided for @imageIsTooLargePleaseChoose.
  ///
  /// In en, this message translates to:
  /// **'Image is too large. Please choose an image under {mb}MB.'**
  String imageIsTooLargePleaseChoose(Object? mb);

  /// No description provided for @imageNotSuitable.
  ///
  /// In en, this message translates to:
  /// **'Image Not Suitable'**
  String get imageNotSuitable;

  /// No description provided for @images.
  ///
  /// In en, this message translates to:
  /// **'{count} / {maxImages} images'**
  String images(Object? count, Object? maxImages);

  /// No description provided for @imagesSeller.
  ///
  /// In en, this message translates to:
  /// **'{totalImageCount} / {maxImages} images  •  {name} Seller'**
  String imagesSeller(Object? totalImageCount, Object? maxImages, Object? name);

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'{unit} in stock'**
  String inStock(Object? unit);

  /// No description provided for @inStock2.
  ///
  /// In en, this message translates to:
  /// **'{qty} {unit} in stock'**
  String inStock2(Object? qty, Object? unit);

  /// No description provided for @inStock3.
  ///
  /// In en, this message translates to:
  /// **'In stock: {unit}'**
  String inStock3(Object? unit);

  /// No description provided for @inTheAppOpenProfileSettings.
  ///
  /// In en, this message translates to:
  /// **'In the app, open Profile → Settings → Account & data → Delete account.'**
  String get inTheAppOpenProfileSettings;

  /// No description provided for @includedOnEveryPlan.
  ///
  /// In en, this message translates to:
  /// **'Included on every plan'**
  String get includedOnEveryPlan;

  /// No description provided for @incorrectEmailOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get incorrectEmailOrPassword;

  /// No description provided for @increaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get increaseQuantity;

  /// No description provided for @individualFarmer.
  ///
  /// In en, this message translates to:
  /// **'Individual Farmer'**
  String get individualFarmer;

  /// No description provided for @individualLocalFarmer.
  ///
  /// In en, this message translates to:
  /// **'Individual Local Farmer'**
  String get individualLocalFarmer;

  /// No description provided for @informationWeCollect.
  ///
  /// In en, this message translates to:
  /// **'Information we collect'**
  String get informationWeCollect;

  /// No description provided for @inspectProductsOnReceiptEspeciallyFresh.
  ///
  /// In en, this message translates to:
  /// **'Inspect products on receipt, especially fresh produce, before paying where possible.'**
  String get inspectProductsOnReceiptEspeciallyFresh;

  /// No description provided for @inspectTheItemsAndCountYour.
  ///
  /// In en, this message translates to:
  /// **'Inspect the items and count your change before completing the payment.'**
  String get inspectTheItemsAndCountYour;

  /// No description provided for @intellectualProperty.
  ///
  /// In en, this message translates to:
  /// **'Intellectual property'**
  String get intellectualProperty;

  /// No description provided for @interactiveMap.
  ///
  /// In en, this message translates to:
  /// **'Interactive map'**
  String get interactiveMap;

  /// No description provided for @interactiveStoreMap.
  ///
  /// In en, this message translates to:
  /// **'Interactive store map'**
  String get interactiveStoreMap;

  /// No description provided for @interferingWithTheAppItsServers.
  ///
  /// In en, this message translates to:
  /// **'Interfering with the app, its servers or other users.'**
  String get interferingWithTheAppItsServers;

  /// No description provided for @invalidImage.
  ///
  /// In en, this message translates to:
  /// **'Invalid image'**
  String get invalidImage;

  /// No description provided for @invalidImageNoProductCouldBe.
  ///
  /// In en, this message translates to:
  /// **'Invalid image — no product could be detected, or the photo is not clear enough.'**
  String get invalidImageNoProductCouldBe;

  /// No description provided for @invalidResponseReceivedFromServer.
  ///
  /// In en, this message translates to:
  /// **'Invalid response received from server.'**
  String get invalidResponseReceivedFromServer;

  /// No description provided for @invalidResponseReceivedFromServerDuring.
  ///
  /// In en, this message translates to:
  /// **'Invalid response received from server during login.'**
  String get invalidResponseReceivedFromServerDuring;

  /// No description provided for @invalidResponseReceivedFromServerDuring2.
  ///
  /// In en, this message translates to:
  /// **'Invalid response received from server during registration.'**
  String get invalidResponseReceivedFromServerDuring2;

  /// No description provided for @isLargerThan5mb.
  ///
  /// In en, this message translates to:
  /// **'{name} is larger than 5MB.'**
  String isLargerThan5mb(Object? name);

  /// No description provided for @isNotASupportedImageFormat.
  ///
  /// In en, this message translates to:
  /// **'{name} is not a supported image format.'**
  String isNotASupportedImageFormat(Object? name);

  /// No description provided for @isPublished.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is published.'**
  String isPublished(Object? name);

  /// No description provided for @isPublishedAndFreshVerifiedFor.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is published and Fresh & Verified for 24 hours.'**
  String isPublishedAndFreshVerifiedFor(Object? name);

  /// No description provided for @isPublishedAs.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is published as {freshnessPercentage}% {freshnessLabel}.'**
  String isPublishedAs(
    Object? name,
    Object? freshnessPercentage,
    Object? freshnessLabel,
  );

  /// No description provided for @isPublishedButBagsakPresyoCould.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is published, but Bagsak Presyo could not be turned on. Try again from Edit product.'**
  String isPublishedButBagsakPresyoCould(Object? name);

  /// No description provided for @isThinking.
  ///
  /// In en, this message translates to:
  /// **'{shortName} is thinking'**
  String isThinking(Object? shortName);

  /// No description provided for @isTyping.
  ///
  /// In en, this message translates to:
  /// **'{sellerName} is typing'**
  String isTyping(Object? sellerName);

  /// No description provided for @isYourBagsakaniAssistantForProducts.
  ///
  /// In en, this message translates to:
  /// **'{name} is your BagsakAni assistant for products, prices, nearby farmers and your orders.'**
  String isYourBagsakaniAssistantForProducts(Object? name);

  /// No description provided for @itJudgesOnlyWhatIsVisible.
  ///
  /// In en, this message translates to:
  /// **'It judges only what is visible in one photo. It cannot detect bacteria, chemical residue, internal spoilage or allergens.'**
  String get itJudgesOnlyWhatIsVisible;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String items(Object? count);

  /// No description provided for @items1.
  ///
  /// In en, this message translates to:
  /// **'Items (1)'**
  String get items1;

  /// No description provided for @items2.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items2;

  /// No description provided for @items3.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String items3(Object? count);

  /// No description provided for @itemsObtainedThroughFraudTheftOr.
  ///
  /// In en, this message translates to:
  /// **'Items obtained through fraud, theft, or other unlawful activity.'**
  String get itemsObtainedThroughFraudTheftOr;

  /// No description provided for @itemsUnrelatedToTheListingS.
  ///
  /// In en, this message translates to:
  /// **'Items unrelated to the listing\'s category or unit.'**
  String get itemsUnrelatedToTheListingS;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @jpgPngOrWebpUnder5mb.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or WEBP, under 5MB'**
  String get jpgPngOrWebpUnder5mb;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @keepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep account'**
  String get keepAccount;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @keepMyVerifiedNumber.
  ///
  /// In en, this message translates to:
  /// **'Keep my verified number'**
  String get keepMyVerifiedNumber;

  /// No description provided for @keepOffer.
  ///
  /// In en, this message translates to:
  /// **'Keep offer'**
  String get keepOffer;

  /// No description provided for @keepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get keepOrder;

  /// No description provided for @keepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get keepRequest;

  /// No description provided for @keepStockAccurateAndMarkItems.
  ///
  /// In en, this message translates to:
  /// **'Keep stock accurate and mark items unavailable when sold out.'**
  String get keepStockAccurateAndMarkItems;

  /// No description provided for @keepYourPasswordPrivateYouAre.
  ///
  /// In en, this message translates to:
  /// **'Keep your password private. You are responsible for activity on your account.'**
  String get keepYourPasswordPrivateYouAre;

  /// No description provided for @keepingReviewsHonestAndHelpful.
  ///
  /// In en, this message translates to:
  /// **'Keeping reviews honest and helpful.'**
  String get keepingReviewsHonestAndHelpful;

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String kmAway(Object? km);

  /// No description provided for @landmarkOrNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Landmark or note (optional)'**
  String get landmarkOrNoteOptional;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @lastSent.
  ///
  /// In en, this message translates to:
  /// **'Last sent: {lastSent}'**
  String lastSent(Object? lastSent);

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {time}'**
  String lastUpdated(Object? time);

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @leftToPreOrder.
  ///
  /// In en, this message translates to:
  /// **'{unit} left to pre-order'**
  String leftToPreOrder(Object? unit);

  /// No description provided for @letBuyersPinAnExactDelivery.
  ///
  /// In en, this message translates to:
  /// **'Let buyers pin an exact delivery drop-off point.'**
  String get letBuyersPinAnExactDelivery;

  /// No description provided for @letSellersPinTheirShopAnd.
  ///
  /// In en, this message translates to:
  /// **'Let sellers pin their shop and store locations on the map.'**
  String get letSellersPinTheirShopAnd;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @limitationOfLiability.
  ///
  /// In en, this message translates to:
  /// **'Limitation of liability'**
  String get limitationOfLiability;

  /// No description provided for @limitsOfTheAssessment.
  ///
  /// In en, this message translates to:
  /// **'Limits of the assessment'**
  String get limitsOfTheAssessment;

  /// No description provided for @listProhibitedOrIllegalProducts.
  ///
  /// In en, this message translates to:
  /// **'List prohibited or illegal products.'**
  String get listProhibitedOrIllegalProducts;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List View'**
  String get listView;

  /// No description provided for @listingsPricesAndAvailability.
  ///
  /// In en, this message translates to:
  /// **'Listings, prices and availability'**
  String get listingsPricesAndAvailability;

  /// No description provided for @listingsWithMisleadingDescriptionsPhotosWeights.
  ///
  /// In en, this message translates to:
  /// **'Listings with misleading descriptions, photos, weights or prices.'**
  String get listingsWithMisleadingDescriptionsPhotosWeights;

  /// No description provided for @liveBagsakaniMarketplaceData.
  ///
  /// In en, this message translates to:
  /// **'Live BagsakAni marketplace data'**
  String get liveBagsakaniMarketplaceData;

  /// No description provided for @liveLocationIsOffShowingThe.
  ///
  /// In en, this message translates to:
  /// **'Live location is off. Showing the meet-up point the buyer chose.'**
  String get liveLocationIsOffShowingThe;

  /// No description provided for @liveLocationSharing.
  ///
  /// In en, this message translates to:
  /// **'Live Location Sharing'**
  String get liveLocationSharing;

  /// No description provided for @loadEarlierMessages.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get loadEarlierMessages;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loading2.
  ///
  /// In en, this message translates to:
  /// **'Loading {title}'**
  String loading2(Object? title);

  /// No description provided for @loadingBuyerLocation.
  ///
  /// In en, this message translates to:
  /// **'Loading buyer location…'**
  String get loadingBuyerLocation;

  /// No description provided for @loadingCart.
  ///
  /// In en, this message translates to:
  /// **'Loading cart'**
  String get loadingCart;

  /// No description provided for @loadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Loading categories'**
  String get loadingCategories;

  /// No description provided for @loadingConversations.
  ///
  /// In en, this message translates to:
  /// **'Loading conversations'**
  String get loadingConversations;

  /// No description provided for @loadingDashboard.
  ///
  /// In en, this message translates to:
  /// **'Loading dashboard'**
  String get loadingDashboard;

  /// No description provided for @loadingMap.
  ///
  /// In en, this message translates to:
  /// **'Loading map'**
  String get loadingMap;

  /// No description provided for @loadingMessages.
  ///
  /// In en, this message translates to:
  /// **'Loading messages'**
  String get loadingMessages;

  /// No description provided for @loadingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Loading notifications'**
  String get loadingNotifications;

  /// No description provided for @loadingOrderSummary.
  ///
  /// In en, this message translates to:
  /// **'Loading order summary'**
  String get loadingOrderSummary;

  /// No description provided for @loadingOrderTracking.
  ///
  /// In en, this message translates to:
  /// **'Loading order tracking'**
  String get loadingOrderTracking;

  /// No description provided for @loadingOrders.
  ///
  /// In en, this message translates to:
  /// **'Loading orders'**
  String get loadingOrders;

  /// No description provided for @loadingProduct.
  ///
  /// In en, this message translates to:
  /// **'Loading product'**
  String get loadingProduct;

  /// No description provided for @loadingProducts.
  ///
  /// In en, this message translates to:
  /// **'Loading products'**
  String get loadingProducts;

  /// No description provided for @loadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading profile'**
  String get loadingProfile;

  /// No description provided for @loadingReviews.
  ///
  /// In en, this message translates to:
  /// **'Loading reviews'**
  String get loadingReviews;

  /// No description provided for @loadingShop.
  ///
  /// In en, this message translates to:
  /// **'Loading shop'**
  String get loadingShop;

  /// No description provided for @loadingShopLocation.
  ///
  /// In en, this message translates to:
  /// **'Loading pickup point'**
  String get loadingShopLocation;

  /// No description provided for @loadingStore.
  ///
  /// In en, this message translates to:
  /// **'Loading store'**
  String get loadingStore;

  /// No description provided for @loadingStoreLocation.
  ///
  /// In en, this message translates to:
  /// **'Loading pickup point'**
  String get loadingStoreLocation;

  /// No description provided for @loadingStores.
  ///
  /// In en, this message translates to:
  /// **'Loading stores'**
  String get loadingStores;

  /// No description provided for @loadingSubscription.
  ///
  /// In en, this message translates to:
  /// **'Loading subscription'**
  String get loadingSubscription;

  /// No description provided for @localGrowersSmallholders.
  ///
  /// In en, this message translates to:
  /// **'Local growers & smallholders'**
  String get localGrowersSmallholders;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @locationAccessIsRequiredToShare.
  ///
  /// In en, this message translates to:
  /// **'Location access is required to share your meet-up location with the seller.'**
  String get locationAccessIsRequiredToShare;

  /// No description provided for @locationAccessIsTurnedOffFor.
  ///
  /// In en, this message translates to:
  /// **'Location access is turned off for BagsakAni. {why}'**
  String locationAccessIsTurnedOffFor(Object? why);

  /// No description provided for @locationFarmAddress.
  ///
  /// In en, this message translates to:
  /// **'Location / Farm Address'**
  String get locationFarmAddress;

  /// No description provided for @locationIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Location is required'**
  String get locationIsRequired;

  /// No description provided for @locationNameFarmSpot.
  ///
  /// In en, this message translates to:
  /// **'Location Name / Farm Spot'**
  String get locationNameFarmSpot;

  /// No description provided for @locationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Location needed'**
  String get locationNeeded;

  /// No description provided for @locationPermissionIsTurnedOffFor.
  ///
  /// In en, this message translates to:
  /// **'Location permission is turned off for BagsakAni. You can enable it in your device settings, or select your location manually on the map.'**
  String get locationPermissionIsTurnedOffFor;

  /// No description provided for @locationPermissionWasNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not allowed. {why}'**
  String locationPermissionWasNotAllowed(Object? why);

  /// No description provided for @locationPermissionWasNotGrantedYou.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not granted. You can still select your location manually on the map.'**
  String get locationPermissionWasNotGrantedYou;

  /// No description provided for @locationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Location Policy'**
  String get locationPolicy;

  /// No description provided for @locationServicesAreTurnedOffYou.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off. You can enable them in your device settings or select your location manually on the map.'**
  String get locationServicesAreTurnedOffYou;

  /// No description provided for @locationSetFromYourPhoneS.
  ///
  /// In en, this message translates to:
  /// **'Location set from your phone\'s GPS.'**
  String get locationSetFromYourPhoneS;

  /// No description provided for @locationSharingStoppedYourSellerCan.
  ///
  /// In en, this message translates to:
  /// **'Location sharing stopped. Your seller can no longer see your live location.'**
  String get locationSharingStoppedYourSellerCan;

  /// No description provided for @locationYourDeviceLocationOnlyWhen.
  ///
  /// In en, this message translates to:
  /// **'Location: your device location, only when you allow it, to show nearby stores and to help you pick an address or shop location.'**
  String get locationYourDeviceLocationOnlyWhen;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @logInWithYourNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Log in with your new password.'**
  String get logInWithYourNewPassword;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @logOut2.
  ///
  /// In en, this message translates to:
  /// **'Log Out?'**
  String get logOut2;

  /// No description provided for @logOut3.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut3;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @lookStraightAtTheCameraKeep.
  ///
  /// In en, this message translates to:
  /// **'Look straight at the camera. Keep your whole face in view.'**
  String get lookStraightAtTheCameraKeep;

  /// No description provided for @lowerThePriceWithBagsakPresyo.
  ///
  /// In en, this message translates to:
  /// **'Lower the price with Bagsak Presyo and nearby buyers get an alert before your harvest spoils.'**
  String get lowerThePriceWithBagsakPresyo;

  /// No description provided for @mAway.
  ///
  /// In en, this message translates to:
  /// **'{km} m away'**
  String mAway(Object? km);

  /// No description provided for @main.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get main;

  /// No description provided for @mainFarm.
  ///
  /// In en, this message translates to:
  /// **'Main farm'**
  String get mainFarm;

  /// No description provided for @makeSureEveryProductIsLegal.
  ///
  /// In en, this message translates to:
  /// **'Make sure every product is legal to sell and safe to use or eat.'**
  String get makeSureEveryProductIsLegal;

  /// No description provided for @makeTheMarketplaceMoreRelevantTo.
  ///
  /// In en, this message translates to:
  /// **'Make the marketplace more relevant to your area.'**
  String get makeTheMarketplaceMoreRelevantTo;

  /// No description provided for @makeThisTheCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Make this the cover photo'**
  String get makeThisTheCoverPhoto;

  /// No description provided for @malwareHackingToolsOrServicesIntended.
  ///
  /// In en, this message translates to:
  /// **'Malware, hacking tools, or services intended to facilitate unauthorized access.'**
  String get malwareHackingToolsOrServicesIntended;

  /// No description provided for @manageYourAddressesDuringCheckout.
  ///
  /// In en, this message translates to:
  /// **'Manage your addresses during checkout.'**
  String get manageYourAddressesDuringCheckout;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @mapServicesSuchAsOpenstreetmapSupply.
  ///
  /// In en, this message translates to:
  /// **'Map services such as OpenStreetMap supply map tiles and routes.'**
  String get mapServicesSuchAsOpenstreetmapSupply;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map View'**
  String get mapView;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @markAsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get markAsCompleted;

  /// No description provided for @markAsReady.
  ///
  /// In en, this message translates to:
  /// **'Mark as ready'**
  String get markAsReady;

  /// No description provided for @marketplaceData.
  ///
  /// In en, this message translates to:
  /// **'Marketplace data'**
  String get marketplaceData;

  /// No description provided for @marketplaceProductPolicy.
  ///
  /// In en, this message translates to:
  /// **'Marketplace & Product Policy'**
  String get marketplaceProductPolicy;

  /// No description provided for @maxDeliveryOrdersPerDayBlank.
  ///
  /// In en, this message translates to:
  /// **'Max delivery orders per day (blank = no limit)'**
  String get maxDeliveryOrdersPerDayBlank;

  /// No description provided for @maximumActiveProducts10.
  ///
  /// In en, this message translates to:
  /// **'Maximum active products: 10'**
  String get maximumActiveProducts10;

  /// No description provided for @maximumActiveProducts100.
  ///
  /// In en, this message translates to:
  /// **'Maximum active products: 100'**
  String get maximumActiveProducts100;

  /// No description provided for @maximumActiveProducts50.
  ///
  /// In en, this message translates to:
  /// **'Maximum active products: 50'**
  String get maximumActiveProducts50;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get maybeLater;

  /// No description provided for @meetAt.
  ///
  /// In en, this message translates to:
  /// **'Meet at: {meetup}'**
  String meetAt(Object? meetup);

  /// No description provided for @meetUpLocation.
  ///
  /// In en, this message translates to:
  /// **'Meet-Up Location'**
  String get meetUpLocation;

  /// No description provided for @meetUpLocationIsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Meet-up location is not available for this order.'**
  String get meetUpLocationIsNotAvailable;

  /// No description provided for @meetUpLocationSaved.
  ///
  /// In en, this message translates to:
  /// **'Meet-up location saved. {message}'**
  String meetUpLocationSaved(Object? message);

  /// No description provided for @meetUpLocationSentToYour.
  ///
  /// In en, this message translates to:
  /// **'Meet-up location sent to your seller.'**
  String get meetUpLocationSentToYour;

  /// No description provided for @meetUpLocationSentYourSeller.
  ///
  /// In en, this message translates to:
  /// **'Meet-up location sent. Your seller can now see where you are.'**
  String get meetUpLocationSentYourSeller;

  /// No description provided for @meetUpPoint.
  ///
  /// In en, this message translates to:
  /// **'Meet-up point'**
  String get meetUpPoint;

  /// No description provided for @meetUpPointConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Meet-up point confirmed {time}'**
  String meetUpPointConfirmed(Object? time);

  /// No description provided for @meetUpWithSeller.
  ///
  /// In en, this message translates to:
  /// **'Meet Up with Seller'**
  String get meetUpWithSeller;

  /// No description provided for @meetUpWithSeller2.
  ///
  /// In en, this message translates to:
  /// **'Meet up with seller'**
  String get meetUpWithSeller2;

  /// No description provided for @meetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Meeting place'**
  String get meetingPlace;

  /// No description provided for @meetingPlaceOrTimeOptional.
  ///
  /// In en, this message translates to:
  /// **'Meeting place or time (optional)'**
  String get meetingPlaceOrTimeOptional;

  /// No description provided for @meetingPlaceSaved.
  ///
  /// In en, this message translates to:
  /// **'Meeting place saved'**
  String get meetingPlaceSaved;

  /// No description provided for @messageTheSeller.
  ///
  /// In en, this message translates to:
  /// **'Message the seller'**
  String get messageTheSeller;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @messagesChatMessagesAndImagesYou.
  ///
  /// In en, this message translates to:
  /// **'Messages: chat messages and images you send to buyers or sellers.'**
  String get messagesChatMessagesAndImagesYou;

  /// No description provided for @messagingPolicy.
  ///
  /// In en, this message translates to:
  /// **'Messaging Policy'**
  String get messagingPolicy;

  /// No description provided for @minQty.
  ///
  /// In en, this message translates to:
  /// **'Min qty'**
  String get minQty;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{m} minutes ago'**
  String minutesAgo(Object? m);

  /// No description provided for @missing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get missing;

  /// No description provided for @misuseBuyerContactOrAddressDetails.
  ///
  /// In en, this message translates to:
  /// **'Misuse buyer contact or address details for anything other than the order.'**
  String get misuseBuyerContactOrAddressDetails;

  /// No description provided for @misusingAnotherPersonSInformationOr.
  ///
  /// In en, this message translates to:
  /// **'Misusing another person\'s information or account.'**
  String get misusingAnotherPersonSInformationOr;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @mobileNumberVerified.
  ///
  /// In en, this message translates to:
  /// **'Mobile number verified'**
  String get mobileNumberVerified;

  /// No description provided for @moderatelyFresh.
  ///
  /// In en, this message translates to:
  /// **'Moderately Fresh'**
  String get moderatelyFresh;

  /// No description provided for @moderatelyFreshAcceptableWithSomeVisible.
  ///
  /// In en, this message translates to:
  /// **'Moderately Fresh — acceptable, with some visible signs of age.'**
  String get moderatelyFreshAcceptableWithSomeVisible;

  /// No description provided for @monthApr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthApr;

  /// No description provided for @monthAug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAug;

  /// No description provided for @monthDec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDec;

  /// No description provided for @monthFeb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFeb;

  /// No description provided for @monthJan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJan;

  /// No description provided for @monthJul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJul;

  /// No description provided for @monthJun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJun;

  /// No description provided for @monthMar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMar;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthNov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNov;

  /// No description provided for @monthOct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOct;

  /// No description provided for @monthSep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSep;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @more2.
  ///
  /// In en, this message translates to:
  /// **'{name} +{count} more'**
  String more2(Object? name, Object? count);

  /// No description provided for @more3.
  ///
  /// In en, this message translates to:
  /// **'{prodName} (+{count} more)'**
  String more3(Object? prodName, Object? count);

  /// No description provided for @moveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get moveLeft;

  /// No description provided for @moveRight.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get moveRight;

  /// No description provided for @moveTheMapOrTapUse.
  ///
  /// In en, this message translates to:
  /// **'Move the map or tap \"Use My Location\".'**
  String get moveTheMapOrTapUse;

  /// No description provided for @moveTheMapSoThePin.
  ///
  /// In en, this message translates to:
  /// **'Move the map so the pin sits exactly where you will meet the seller.'**
  String get moveTheMapSoThePin;

  /// No description provided for @moveTheMapToYourMeeting.
  ///
  /// In en, this message translates to:
  /// **'Move the map to your meeting spot, or tap \"Use My Current Location\".'**
  String get moveTheMapToYourMeeting;

  /// No description provided for @moveTheMapToYourSpot.
  ///
  /// In en, this message translates to:
  /// **'Move the map to your spot, or tap \"Use My Location\".'**
  String get moveTheMapToYourSpot;

  /// No description provided for @multipleLocations.
  ///
  /// In en, this message translates to:
  /// **'Multiple locations'**
  String get multipleLocations;

  /// No description provided for @multipleStoreLocations.
  ///
  /// In en, this message translates to:
  /// **'Multiple store locations'**
  String get multipleStoreLocations;

  /// No description provided for @municipality4thDistrict.
  ///
  /// In en, this message translates to:
  /// **'Municipality (4th District)'**
  String get municipality4thDistrict;

  /// No description provided for @mustBeLowerThanRegularPrice.
  ///
  /// In en, this message translates to:
  /// **'Must be lower than regular price'**
  String get mustBeLowerThanRegularPrice;

  /// No description provided for @mustBeLowerThanYourRegular.
  ///
  /// In en, this message translates to:
  /// **'Must be lower than your regular price'**
  String get mustBeLowerThanYourRegular;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccount;

  /// No description provided for @myAddresses.
  ///
  /// In en, this message translates to:
  /// **'My Addresses'**
  String get myAddresses;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @myPlan.
  ///
  /// In en, this message translates to:
  /// **'My Plan'**
  String get myPlan;

  /// No description provided for @myProducts.
  ///
  /// In en, this message translates to:
  /// **'My Products'**
  String get myProducts;

  /// No description provided for @myReviews.
  ///
  /// In en, this message translates to:
  /// **'My Reviews'**
  String get myReviews;

  /// No description provided for @myShop.
  ///
  /// In en, this message translates to:
  /// **'My Shop'**
  String get myShop;

  /// No description provided for @myStore.
  ///
  /// In en, this message translates to:
  /// **'My Store'**
  String get myStore;

  /// No description provided for @n14DaysGivenOncePerAccount.
  ///
  /// In en, this message translates to:
  /// **'14 days, given once per account (and per email address) to new sellers.'**
  String get n14DaysGivenOncePerAccount;

  /// No description provided for @n150AiFreshnessScansPer90.
  ///
  /// In en, this message translates to:
  /// **'150 AI Freshness Scans per 90-day term (they do not refill monthly; renewing starts a new term with a new 150).'**
  String get n150AiFreshnessScansPer90;

  /// No description provided for @n1HourAgo.
  ///
  /// In en, this message translates to:
  /// **'1 hour ago'**
  String get n1HourAgo;

  /// No description provided for @n1MinuteAgo.
  ///
  /// In en, this message translates to:
  /// **'1 minute ago'**
  String get n1MinuteAgo;

  /// No description provided for @n1Month.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get n1Month;

  /// No description provided for @n1ProductPromotionAnd1Featured.
  ///
  /// In en, this message translates to:
  /// **'1 product promotion and 1 featured product every 30 days (each runs for 7 days).'**
  String get n1ProductPromotionAnd1Featured;

  /// No description provided for @n1Review.
  ///
  /// In en, this message translates to:
  /// **'1 review'**
  String get n1Review;

  /// No description provided for @n30AiFreshnessScansForThe.
  ///
  /// In en, this message translates to:
  /// **'30 AI Freshness Scans for the whole trial.'**
  String get n30AiFreshnessScansForThe;

  /// No description provided for @n30AiFreshnessScansPer30.
  ///
  /// In en, this message translates to:
  /// **'30 AI Freshness Scans per 30 days.'**
  String get n30AiFreshnessScansPer30;

  /// No description provided for @n3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get n3Months;

  /// No description provided for @n3ProductPromotionsAnd3Featured.
  ///
  /// In en, this message translates to:
  /// **'3 product promotions and 3 featured products every 30 days.'**
  String get n3ProductPromotionsAnd3Featured;

  /// No description provided for @n4thDistrictProduceHubPresets.
  ///
  /// In en, this message translates to:
  /// **'4th District Produce Hub Presets:'**
  String get n4thDistrictProduceHubPresets;

  /// No description provided for @n5AiFreshnessScansPerCalendar.
  ///
  /// In en, this message translates to:
  /// **'5 AI Freshness Scans per calendar month.'**
  String get n5AiFreshnessScansPerCalendar;

  /// No description provided for @n6DigitCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get n6DigitCode;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// No description provided for @nameMustBeAtLeast2.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters long'**
  String get nameMustBeAtLeast2;

  /// No description provided for @navigationAppUnavailableShowingAStraight.
  ///
  /// In en, this message translates to:
  /// **'Navigation app unavailable. Showing a straight-line guide.'**
  String get navigationAppUnavailableShowingAStraight;

  /// No description provided for @navigationAppUnavailableShowingTheRoute.
  ///
  /// In en, this message translates to:
  /// **'Navigation app unavailable. Showing the route on the map.'**
  String get navigationAppUnavailableShowingTheRoute;

  /// No description provided for @nearMe.
  ///
  /// In en, this message translates to:
  /// **'Near Me'**
  String get nearMe;

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @nearby2.
  ///
  /// In en, this message translates to:
  /// **'Nearby · {distance}'**
  String nearby2(Object? distance);

  /// No description provided for @nearbyStoreMap.
  ///
  /// In en, this message translates to:
  /// **'Nearby store map'**
  String get nearbyStoreMap;

  /// No description provided for @nearbyStores.
  ///
  /// In en, this message translates to:
  /// **'Nearby Stores'**
  String get nearbyStores;

  /// No description provided for @nearestFirst.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get nearestFirst;

  /// No description provided for @needsReviewTheAiCouldNot.
  ///
  /// In en, this message translates to:
  /// **'Needs review — the AI could not decide with confidence.'**
  String get needsReviewTheAiCouldNot;

  /// No description provided for @networkErrorPleaseCheckYourConnection.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection and try again.'**
  String get networkErrorPleaseCheckYourConnection;

  /// No description provided for @newBanner.
  ///
  /// In en, this message translates to:
  /// **'New banner'**
  String get newBanner;

  /// No description provided for @newHarvest.
  ///
  /// In en, this message translates to:
  /// **'New harvest'**
  String get newHarvest;

  /// No description provided for @newHarvest2.
  ///
  /// In en, this message translates to:
  /// **'New Harvest'**
  String get newHarvest2;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @newMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get newMessages;

  /// No description provided for @newOrdersFromBuyersWillShow.
  ///
  /// In en, this message translates to:
  /// **'New orders from buyers will show up here.'**
  String get newOrdersFromBuyersWillShow;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @newPassword2.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword2;

  /// No description provided for @newPhotoCoverPhotoTapFor.
  ///
  /// In en, this message translates to:
  /// **'New photo, cover photo. Tap for options'**
  String get newPhotoCoverPhotoTapFor;

  /// No description provided for @newPhotoTapForOptions.
  ///
  /// In en, this message translates to:
  /// **'New photo. Tap for options'**
  String get newPhotoTapForOptions;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSale;

  /// No description provided for @newSellersStartWithA14.
  ///
  /// In en, this message translates to:
  /// **'New sellers start with a 14-day Pro Trial'**
  String get newSellersStartWithA14;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextStore.
  ///
  /// In en, this message translates to:
  /// **'Next store'**
  String get nextStore;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get noAccountYet;

  /// No description provided for @noAddressSaved.
  ///
  /// In en, this message translates to:
  /// **'No address saved'**
  String get noAddressSaved;

  /// No description provided for @noAddressWasFoundForThis.
  ///
  /// In en, this message translates to:
  /// **'No address was found for this location.'**
  String get noAddressWasFoundForThis;

  /// No description provided for @noAddressYet.
  ///
  /// In en, this message translates to:
  /// **'No address yet'**
  String get noAddressYet;

  /// No description provided for @noApplicationYet.
  ///
  /// In en, this message translates to:
  /// **'No application yet'**
  String get noApplicationYet;

  /// No description provided for @noBannerYet.
  ///
  /// In en, this message translates to:
  /// **'No banner yet.'**
  String get noBannerYet;

  /// No description provided for @noCameraIsAvailableOnThis.
  ///
  /// In en, this message translates to:
  /// **'No camera is available on this device.'**
  String get noCameraIsAvailableOnThis;

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChatsYet;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnection;

  /// No description provided for @noConnectionCheckYourInternetAnd.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get noConnectionCheckYourInternetAnd;

  /// No description provided for @noConnectionToTheServerCheck.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet and try again.'**
  String get noConnectionToTheServerCheck;

  /// No description provided for @noConnectionToTheServerPlease.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Please check your internet and try again.'**
  String get noConnectionToTheServerPlease;

  /// No description provided for @noConversationsYet.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversationsYet;

  /// No description provided for @noFakeReviewsPaidReviewsOr.
  ///
  /// In en, this message translates to:
  /// **'No fake reviews, paid reviews, or reviews of your own shop.'**
  String get noFakeReviewsPaidReviewsOr;

  /// No description provided for @noFalseOrMisleadingClaims.
  ///
  /// In en, this message translates to:
  /// **'No false or misleading claims.'**
  String get noFalseOrMisleadingClaims;

  /// No description provided for @noFollowersYet.
  ///
  /// In en, this message translates to:
  /// **'No followers yet'**
  String get noFollowersYet;

  /// No description provided for @noHarassmentAbusiveLanguageOrPersonal.
  ///
  /// In en, this message translates to:
  /// **'No harassment, abusive language or personal information.'**
  String get noHarassmentAbusiveLanguageOrPersonal;

  /// No description provided for @noInternetConnectionPleaseCheckYour.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network and try again.'**
  String get noInternetConnectionPleaseCheckYour;

  /// No description provided for @noItemsSelected.
  ///
  /// In en, this message translates to:
  /// **'No items selected'**
  String get noItemsSelected;

  /// No description provided for @noItemsSelected2.
  ///
  /// In en, this message translates to:
  /// **'No items selected.'**
  String get noItemsSelected2;

  /// No description provided for @noLocationSetYetUseYour.
  ///
  /// In en, this message translates to:
  /// **'No location set yet. Use your current location or choose your town.'**
  String get noLocationSetYetUseYour;

  /// No description provided for @noMapAppFoundShowingThe.
  ///
  /// In en, this message translates to:
  /// **'No map app found. Showing the store here.'**
  String get noMapAppFoundShowingThe;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatches;

  /// No description provided for @noMatchingStores.
  ///
  /// In en, this message translates to:
  /// **'No matching stores'**
  String get noMatchingStores;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @noNearbyStores.
  ///
  /// In en, this message translates to:
  /// **'No nearby stores'**
  String get noNearbyStores;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @noOptionsAddedTheProductIs.
  ///
  /// In en, this message translates to:
  /// **'No options added — the product is sold using the stock quantity above.'**
  String get noOptionsAddedTheProductIs;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No {selectedFilter} orders'**
  String noOrders(Object? selectedFilter);

  /// No description provided for @noOrdersInThisPeriodYet.
  ///
  /// In en, this message translates to:
  /// **'No orders in this period yet.'**
  String get noOrdersInThisPeriodYet;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @noPhotoWasCapturedPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'No photo was captured. Please try again.'**
  String get noPhotoWasCapturedPleaseTry;

  /// No description provided for @noPhotoWasTakenPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'No photo was taken. Please try again.'**
  String get noPhotoWasTakenPleaseTry;

  /// No description provided for @noPlansAreAvailableRightNow.
  ///
  /// In en, this message translates to:
  /// **'No plans are available right now.'**
  String get noPlansAreAvailableRightNow;

  /// No description provided for @noProductsAvailableIn.
  ///
  /// In en, this message translates to:
  /// **'No products available in {selectedCategory}'**
  String noProductsAvailableIn(Object? selectedCategory);

  /// No description provided for @noProductsAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'No products available yet'**
  String get noProductsAvailableYet;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @noReviewManipulationSuchAsPressuring.
  ///
  /// In en, this message translates to:
  /// **'No review manipulation, such as pressuring buyers or trading reviews.'**
  String get noReviewManipulationSuchAsPressuring;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews'**
  String get noReviews;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @noSalesInThisPeriodYet.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period yet.'**
  String get noSalesInThisPeriodYet;

  /// No description provided for @noSalesInThisRange.
  ///
  /// In en, this message translates to:
  /// **'No sales in this range.'**
  String get noSalesInThisRange;

  /// No description provided for @noScansRemaining.
  ///
  /// In en, this message translates to:
  /// **'No scans remaining'**
  String get noScansRemaining;

  /// No description provided for @noScheduledSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No scheduled sales yet.'**
  String get noScheduledSalesYet;

  /// No description provided for @noSellerOrParticipantWasSupplied.
  ///
  /// In en, this message translates to:
  /// **'No seller or participant was supplied for this chat.'**
  String get noSellerOrParticipantWasSupplied;

  /// No description provided for @noSellerProfileYet.
  ///
  /// In en, this message translates to:
  /// **'No seller profile yet'**
  String get noSellerProfileYet;

  /// No description provided for @noShopLocationSavedYet.
  ///
  /// In en, this message translates to:
  /// **'No pickup point saved yet.'**
  String get noShopLocationSavedYet;

  /// No description provided for @noSpaceAtTheStartOr.
  ///
  /// In en, this message translates to:
  /// **'No space at the start or end'**
  String get noSpaceAtTheStartOr;

  /// No description provided for @noStarReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No {starFilter}-star reviews yet.'**
  String noStarReviewsYet(Object? starFilter);

  /// No description provided for @noStoreLocationSelectedYet.
  ///
  /// In en, this message translates to:
  /// **'No pickup point chosen yet.'**
  String get noStoreLocationSelectedYet;

  /// No description provided for @noStoresFound.
  ///
  /// In en, this message translates to:
  /// **'No stores found'**
  String get noStoresFound;

  /// No description provided for @noStoresMatchTheseFilters.
  ///
  /// In en, this message translates to:
  /// **'No stores match these filters.'**
  String get noStoresMatchTheseFilters;

  /// No description provided for @noStoresOnTheMapYet.
  ///
  /// In en, this message translates to:
  /// **'No stores here yet'**
  String get noStoresOnTheMapYet;

  /// No description provided for @noStoresWithinKmOfYou.
  ///
  /// In en, this message translates to:
  /// **'No stores within {nearbyRadiusKm} km of you yet.'**
  String noStoresWithinKmOfYou(Object? nearbyRadiusKm);

  /// No description provided for @noSubscription.
  ///
  /// In en, this message translates to:
  /// **'NO SUBSCRIPTION'**
  String get noSubscription;

  /// No description provided for @noYet.
  ///
  /// In en, this message translates to:
  /// **'No {tabLabel} yet'**
  String noYet(Object? tabLabel);

  /// No description provided for @nobodyHereMatches.
  ///
  /// In en, this message translates to:
  /// **'Nobody here matches \"{search}\".'**
  String nobodyHereMatches(Object? search);

  /// No description provided for @notAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get notAllowed;

  /// No description provided for @notAllowedOnBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Not allowed on BagsakAni'**
  String get notAllowedOnBagsakani;

  /// No description provided for @notApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not applicable'**
  String get notApplicable;

  /// No description provided for @notApproved.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get notApproved;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @notAvailableFrom.
  ///
  /// In en, this message translates to:
  /// **'Not available from {blockedSellers}'**
  String notAvailableFrom(Object? blockedSellers);

  /// No description provided for @notChosenYet.
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet'**
  String get notChosenYet;

  /// No description provided for @notFollowingAnyoneYet.
  ///
  /// In en, this message translates to:
  /// **'Not following anyone yet'**
  String get notFollowingAnyoneYet;

  /// No description provided for @notFresh.
  ///
  /// In en, this message translates to:
  /// **'Not Fresh'**
  String get notFresh;

  /// No description provided for @notFreshVisibleSignsOfPoor.
  ///
  /// In en, this message translates to:
  /// **'Not Fresh — visible signs of poor freshness.'**
  String get notFreshVisibleSignsOfPoor;

  /// No description provided for @notIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get notIncluded;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @notOnMap.
  ///
  /// In en, this message translates to:
  /// **'Not on map'**
  String get notOnMap;

  /// No description provided for @notOnTheMapYet.
  ///
  /// In en, this message translates to:
  /// **'Not on the map yet'**
  String get notOnTheMapYet;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @notSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved: {saveError}'**
  String notSaved(Object? saveError);

  /// No description provided for @notScanned.
  ///
  /// In en, this message translates to:
  /// **'Not scanned'**
  String get notScanned;

  /// No description provided for @notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent.'**
  String get notSent;

  /// No description provided for @notSentTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Try again'**
  String get notSentTryAgain;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @notVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get notVerified;

  /// No description provided for @notVerifiedTapToStart.
  ///
  /// In en, this message translates to:
  /// **'Not verified — tap to start'**
  String get notVerifiedTapToStart;

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYet;

  /// No description provided for @notYetAnalyzed.
  ///
  /// In en, this message translates to:
  /// **'Not yet analyzed'**
  String get notYetAnalyzed;

  /// No description provided for @notYetPublished.
  ///
  /// In en, this message translates to:
  /// **'not yet published'**
  String get notYetPublished;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note: {text}'**
  String note(Object? text);

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @nothingFoundForTryANearby.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for \"{query}\". Try a nearby landmark.'**
  String nothingFoundForTryANearby(Object? query);

  /// No description provided for @nothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{text}\".'**
  String nothingMatches(Object? text);

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettings;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String notificationsUnread(Object? count);

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @npcRegistration.
  ///
  /// In en, this message translates to:
  /// **'NPC registration'**
  String get npcRegistration;

  /// No description provided for @number.
  ///
  /// In en, this message translates to:
  /// **'{provider} number'**
  String number(Object? provider);

  /// No description provided for @numberCopied.
  ///
  /// In en, this message translates to:
  /// **'{provider} number copied.'**
  String numberCopied(Object? provider);

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @october62026.
  ///
  /// In en, this message translates to:
  /// **'October 6, 2026'**
  String get october62026;

  /// No description provided for @october72026.
  ///
  /// In en, this message translates to:
  /// **'October 7, 2026'**
  String get october72026;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @off2.
  ///
  /// In en, this message translates to:
  /// **'{bagsakDiscountPercentage}% OFF'**
  String off2(Object? bagsakDiscountPercentage);

  /// No description provided for @offBuyersCanMeetUpOr.
  ///
  /// In en, this message translates to:
  /// **'Off: buyers can meet up or pick up only.'**
  String get offBuyersCanMeetUpOr;

  /// No description provided for @offerEnded.
  ///
  /// In en, this message translates to:
  /// **'Offer ended: {name}'**
  String offerEnded(Object? name);

  /// No description provided for @offerEnds.
  ///
  /// In en, this message translates to:
  /// **'Offer ends: {bagsakExpiresAt}'**
  String offerEnds(Object? bagsakExpiresAt);

  /// No description provided for @offerExcessSupplyAtADiscount.
  ///
  /// In en, this message translates to:
  /// **'Offer excess supply at a discount to alert nearby buyers in the 4th District.'**
  String get offerExcessSupplyAtADiscount;

  /// No description provided for @officialBagsakaniHelp.
  ///
  /// In en, this message translates to:
  /// **'Official BagsakAni help: {where}'**
  String officialBagsakaniHelp(Object? where);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @onBuyersCanChooseDelivery.
  ///
  /// In en, this message translates to:
  /// **'On: buyers can choose Delivery.'**
  String get onBuyersCanChooseDelivery;

  /// No description provided for @onFreeYouCannotAddProducts.
  ///
  /// In en, this message translates to:
  /// **'On Free, you cannot add products or photos beyond the Free limits.'**
  String get onFreeYouCannotAddProducts;

  /// No description provided for @onLabel.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get onLabel;

  /// No description provided for @onSaleNowWas.
  ///
  /// In en, this message translates to:
  /// **'On sale now: {unit} (was {price})'**
  String onSaleNowWas(Object? unit, Object? price);

  /// No description provided for @onTheMap.
  ///
  /// In en, this message translates to:
  /// **'On the map'**
  String get onTheMap;

  /// No description provided for @onTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get onTheWay;

  /// No description provided for @onceTheSellerHasMarkedThe.
  ///
  /// In en, this message translates to:
  /// **'Once the seller has marked the order Ready, contact the seller through chat instead.'**
  String get onceTheSellerHasMarkedThe;

  /// No description provided for @oneMoment.
  ///
  /// In en, this message translates to:
  /// **'One moment.'**
  String get oneMoment;

  /// No description provided for @oneOfTheProductsIsNo.
  ///
  /// In en, this message translates to:
  /// **'One of the products is no longer available.'**
  String get oneOfTheProductsIsNo;

  /// No description provided for @onePersonOrBusinessShouldNot.
  ///
  /// In en, this message translates to:
  /// **'One person or business should not create accounts to avoid limits, suspensions or the one-time free trial.'**
  String get onePersonOrBusinessShouldNot;

  /// No description provided for @onePhotoCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'One photo could not be read and was skipped.'**
  String get onePhotoCouldNotBeRead;

  /// No description provided for @onePhotoIsOverMbAnd.
  ///
  /// In en, this message translates to:
  /// **'One photo is over {mb}MB and was skipped.'**
  String onePhotoIsOverMbAnd(Object? mb);

  /// No description provided for @onlyAFreshResultGivesA.
  ///
  /// In en, this message translates to:
  /// **'Only a Fresh result gives a listing the \"Fresh & Verified\" badge, and the badge expires after a limited time, so it reflects a recent scan only.'**
  String get onlyAFreshResultGivesA;

  /// No description provided for @onlyApprovedSellersCanUseThis.
  ///
  /// In en, this message translates to:
  /// **'Only approved sellers can use this feature.'**
  String get onlyApprovedSellersCanUseThis;

  /// No description provided for @onlyAvailableInStock.
  ///
  /// In en, this message translates to:
  /// **'Only {maxQuantity} available in stock.'**
  String onlyAvailableInStock(Object? maxQuantity);

  /// No description provided for @onlyMorePhotoSCanBe.
  ///
  /// In en, this message translates to:
  /// **'Only {remainingSlots} more photo(s) can be added right now; the rest were skipped.'**
  String onlyMorePhotoSCanBe(Object? remainingSlots);

  /// No description provided for @onlyPayThroughTheAgreedMethod.
  ///
  /// In en, this message translates to:
  /// **'Only pay through the agreed method for your order or plan.'**
  String get onlyPayThroughTheAgreedMethod;

  /// No description provided for @onlyPhotosCanBeAttachedTo.
  ///
  /// In en, this message translates to:
  /// **'Only {kMaxReviewPhotos} photos can be attached to a review.'**
  String onlyPhotosCanBeAttachedTo(Object? kMaxReviewPhotos);

  /// No description provided for @onlyYouShouldBeInThe.
  ///
  /// In en, this message translates to:
  /// **'Only you should be in the photo.'**
  String get onlyYouShouldBeInThe;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @open24Hours.
  ///
  /// In en, this message translates to:
  /// **'Open 24 hours'**
  String get open24Hours;

  /// No description provided for @openGcash.
  ///
  /// In en, this message translates to:
  /// **'Open GCash.'**
  String get openGcash;

  /// No description provided for @openNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get openNow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @openTheLinkInThatEmail.
  ///
  /// In en, this message translates to:
  /// **'Open the link in that email, then come back and tap \"I\'ve verified my email\". Check your spam folder if you don\'t see it.'**
  String get openTheLinkInThatEmail;

  /// No description provided for @openTheOrderInMyOrders.
  ///
  /// In en, this message translates to:
  /// **'Open the order in My Orders and tap Cancel while it is Pre-order, Waiting for the seller or Preparing. The seller is notified automatically.'**
  String get openTheOrderInMyOrders;

  /// No description provided for @openTheProductAndTapChat.
  ///
  /// In en, this message translates to:
  /// **'Open the product and tap Chat to talk to the seller. If that does not help, contact support below.'**
  String get openTheProductAndTapChat;

  /// No description provided for @openingHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get openingHours;

  /// No description provided for @openingTime.
  ///
  /// In en, this message translates to:
  /// **'Opening Time'**
  String get openingTime;

  /// No description provided for @opens.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get opens;

  /// No description provided for @opens2.
  ///
  /// In en, this message translates to:
  /// **'Opens {format}'**
  String opens2(Object? format);

  /// No description provided for @operatingDays.
  ///
  /// In en, this message translates to:
  /// **'Operating days'**
  String get operatingDays;

  /// No description provided for @option.
  ///
  /// In en, this message translates to:
  /// **'Option {index}'**
  String option(Object? index);

  /// No description provided for @optionNeedsAtLeastAColour.
  ///
  /// In en, this message translates to:
  /// **'Option {i} needs at least a colour or a size.'**
  String optionNeedsAtLeastAColour(Object? i);

  /// No description provided for @optionalAddColourOrSizeChoices.
  ///
  /// In en, this message translates to:
  /// **'Optional. Add colour or size choices (e.g. Red / 1kg pack) when your product comes in different variations. Buyers must pick one before ordering, and stock is tracked per option.'**
  String get optionalAddColourOrSizeChoices;

  /// No description provided for @orMore.
  ///
  /// In en, this message translates to:
  /// **'{unit} or more'**
  String orMore(Object? unit);

  /// No description provided for @orScanThisQrCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Or scan this QR code in {provider}'**
  String orScanThisQrCodeIn(Object? provider);

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderNumber}'**
  String order(Object? orderNumber);

  /// No description provided for @orderAccepted.
  ///
  /// In en, this message translates to:
  /// **'Order accepted'**
  String get orderAccepted;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelled;

  /// No description provided for @orderCompleted.
  ///
  /// In en, this message translates to:
  /// **'Order completed'**
  String get orderCompleted;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @orderMarked.
  ///
  /// In en, this message translates to:
  /// **'Order marked: {transactionMethod}'**
  String orderMarked(Object? transactionMethod);

  /// No description provided for @orderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed!'**
  String get orderPlaced;

  /// No description provided for @orderPlaced2.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get orderPlaced2;

  /// No description provided for @orderReceived.
  ///
  /// In en, this message translates to:
  /// **'Order Received'**
  String get orderReceived;

  /// No description provided for @orderReceived2.
  ///
  /// In en, this message translates to:
  /// **'Order received'**
  String get orderReceived2;

  /// No description provided for @orderRefundsAreArrangedBetweenBuyer.
  ///
  /// In en, this message translates to:
  /// **'Order refunds are arranged between buyer and seller because payment is made directly to the seller. Subscription refunds follow the Subscription Policy.'**
  String get orderRefundsAreArrangedBetweenBuyer;

  /// No description provided for @orderS.
  ///
  /// In en, this message translates to:
  /// **'{h} — {h2} order(s)'**
  String orderS(Object? h, Object? h2);

  /// No description provided for @orderSubscriptionAndPaymentRecordsAre.
  ///
  /// In en, this message translates to:
  /// **'Order, subscription and payment records are kept separately and are not automatically deleted after 30 days. They may be retained for accounting, dispute, fraud-prevention or legal purposes.'**
  String get orderSubscriptionAndPaymentRecordsAre;

  /// No description provided for @orderUpdatesAndBagsakPresyoAlerts.
  ///
  /// In en, this message translates to:
  /// **'Order updates and Bagsak Presyo alerts will show up here.'**
  String get orderUpdatesAndBagsakPresyoAlerts;

  /// No description provided for @ordered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get ordered;

  /// No description provided for @orderingFairlyAndSafely.
  ///
  /// In en, this message translates to:
  /// **'Ordering fairly and safely.'**
  String get orderingFairlyAndSafely;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @orders2.
  ///
  /// In en, this message translates to:
  /// **'{index} orders'**
  String orders2(Object? index);

  /// No description provided for @ordersAndCancellation.
  ///
  /// In en, this message translates to:
  /// **'Orders and cancellation'**
  String get ordersAndCancellation;

  /// No description provided for @ordersArePaidByCashOn.
  ///
  /// In en, this message translates to:
  /// **'Orders are paid by Cash on Delivery, directly to the seller. Seller plans are covered in the Subscription and Payment policies. BagsakAni does not hold order payments, so refunds for orders are settled between the buyer and the seller.'**
  String get ordersArePaidByCashOn;

  /// No description provided for @ordersInProgressMustBeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Orders in progress must be completed or cancelled first. Admin accounts are closed by the BagsakAni team instead.'**
  String get ordersInProgressMustBeCompleted;

  /// No description provided for @ordersMoveThroughPreOrderAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Orders move through: Pre-order (awaiting harvest), Waiting for the seller, Preparing, Ready (on the way, ready to meet or ready for pickup), and Completed.'**
  String get ordersMoveThroughPreOrderAwaiting;

  /// No description provided for @ordersWithThisStatusWillShow.
  ///
  /// In en, this message translates to:
  /// **'Orders with this status will show up here.'**
  String get ordersWithThisStatusWillShow;

  /// No description provided for @ordersYouPlaceWillShowUp.
  ///
  /// In en, this message translates to:
  /// **'Orders you place will show up here.'**
  String get ordersYouPlaceWillShowUp;

  /// No description provided for @organicProduce.
  ///
  /// In en, this message translates to:
  /// **'Organic Produce'**
  String get organicProduce;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @otherFarmProduce.
  ///
  /// In en, this message translates to:
  /// **'Other Farm Produce'**
  String get otherFarmProduce;

  /// No description provided for @otherUsersOnlyAsNeededSellers.
  ///
  /// In en, this message translates to:
  /// **'Other users, only as needed: sellers see the buyer name, contact number and delivery or meet-up details of their orders; buyers see a seller\'s shop profile, location and listings.'**
  String get otherUsersOnlyAsNeededSellers;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @outOfStock2.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStock2;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordChangeIsNotAvailableFor.
  ///
  /// In en, this message translates to:
  /// **'Password change is not available for this sign-in. Please log out and log in again.'**
  String get passwordChangeIsNotAvailableFor;

  /// No description provided for @passwordIsTooWeakPleaseChoose.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please choose a stronger password.'**
  String get passwordIsTooWeakPleaseChoose;

  /// No description provided for @passwordIsTooWeakPleaseChoose2.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please choose a stronger one.'**
  String get passwordIsTooWeakPleaseChoose2;

  /// No description provided for @passwordMustBeAtLeastCharacters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {passwordMinLength} characters.'**
  String passwordMustBeAtLeastCharacters(Object? passwordMinLength);

  /// No description provided for @passwordMustBeAtMostCharacters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at most {passwordMaxLength} characters.'**
  String passwordMustBeAtMostCharacters(Object? passwordMaxLength);

  /// No description provided for @passwordMustContainALowercaseLetter.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a lowercase letter.'**
  String get passwordMustContainALowercaseLetter;

  /// No description provided for @passwordMustContainANumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a number.'**
  String get passwordMustContainANumber;

  /// No description provided for @passwordMustContainASpecialCharacter.
  ///
  /// In en, this message translates to:
  /// **'Password must contain a special character.'**
  String get passwordMustContainASpecialCharacter;

  /// No description provided for @passwordMustContainAnUppercaseLetter.
  ///
  /// In en, this message translates to:
  /// **'Password must contain an uppercase letter.'**
  String get passwordMustContainAnUppercaseLetter;

  /// No description provided for @passwordMustNotContainYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Password must not contain your email name.'**
  String get passwordMustNotContainYourEmail;

  /// No description provided for @passwordMustNotStartOrEnd.
  ///
  /// In en, this message translates to:
  /// **'Password must not start or end with a space.'**
  String get passwordMustNotStartOrEnd;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdated;

  /// No description provided for @passwordUpdatedYouCanNowLog.
  ///
  /// In en, this message translates to:
  /// **'Password updated. You can now log in with your new password.'**
  String get passwordUpdatedYouCanNowLog;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordsDoNotMatch2.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch2;

  /// No description provided for @pastOrdersItemsAmountsDatesStatus.
  ///
  /// In en, this message translates to:
  /// **'Past orders (items, amounts, dates, status, and the recipient name and address used). Phone numbers, map pins and delivery notes on those orders are removed.'**
  String get pastOrdersItemsAmountsDatesStatus;

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay {price}'**
  String pay(Object? price);

  /// No description provided for @payForPlan.
  ///
  /// In en, this message translates to:
  /// **'Pay for plan'**
  String get payForPlan;

  /// No description provided for @payInCash.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash'**
  String get payInCash;

  /// No description provided for @payInCashWhenYouReceive.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash when you receive your order.'**
  String get payInCashWhenYouReceive;

  /// No description provided for @payWhenYouGetYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Pay {total} when you get your order.'**
  String payWhenYouGetYourOrder(Object? total);

  /// No description provided for @payWhenYouGetYourOrder2.
  ///
  /// In en, this message translates to:
  /// **'Pay {total} ({method}) when you get your order.'**
  String payWhenYouGetYourOrder2(Object? total, Object? method);

  /// No description provided for @payOnlineWhenAccepted.
  ///
  /// In en, this message translates to:
  /// **'Pay {total} to the account shown once the order is accepted. We tell you when.'**
  String payOnlineWhenAccepted(String total);

  /// No description provided for @payWithGcash.
  ///
  /// In en, this message translates to:
  /// **'Pay with GCash'**
  String get payWithGcash;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @paymentDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get paymentDate;

  /// No description provided for @paymentDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Payment details unavailable'**
  String get paymentDetailsUnavailable;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get paymentHistory;

  /// No description provided for @paymentIsCashOnDeliveryTo.
  ///
  /// In en, this message translates to:
  /// **'Payment is Cash on Delivery to the seller, so there is no in-app refund. Any refund or replacement is arranged with the seller.'**
  String get paymentIsCashOnDeliveryTo;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get paymentMethods;

  /// No description provided for @paymentPolicy.
  ///
  /// In en, this message translates to:
  /// **'Payment Policy'**
  String get paymentPolicy;

  /// No description provided for @paymentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get paymentReceipt;

  /// No description provided for @paymentRejected.
  ///
  /// In en, this message translates to:
  /// **'Payment Rejected'**
  String get paymentRejected;

  /// No description provided for @paymentSecurity.
  ///
  /// In en, this message translates to:
  /// **'Payment security'**
  String get paymentSecurity;

  /// No description provided for @paymentSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Payment Submitted'**
  String get paymentSubmitted;

  /// No description provided for @paymentSubmittedWaitingForAdminVerification.
  ///
  /// In en, this message translates to:
  /// **'Payment submitted. Waiting for admin verification.'**
  String get paymentSubmittedWaitingForAdminVerification;

  /// No description provided for @paymentSubscriptionsAndRefunds.
  ///
  /// In en, this message translates to:
  /// **'Payment, subscriptions and refunds'**
  String get paymentSubscriptionsAndRefunds;

  /// No description provided for @paymentUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Payment under review'**
  String get paymentUnderReview;

  /// No description provided for @peakBuyingHours.
  ///
  /// In en, this message translates to:
  /// **'Peak buying hours'**
  String get peakBuyingHours;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @pendingAdminReview.
  ///
  /// In en, this message translates to:
  /// **'Pending admin review'**
  String get pendingAdminReview;

  /// No description provided for @pendingApproval.
  ///
  /// In en, this message translates to:
  /// **'PENDING APPROVAL'**
  String get pendingApproval;

  /// No description provided for @pendingApproval2.
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pendingApproval2;

  /// No description provided for @pendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get pendingVerification;

  /// No description provided for @peopleYouFollowWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'People you follow will appear here.'**
  String get peopleYouFollowWillAppearHere;

  /// No description provided for @per.
  ///
  /// In en, this message translates to:
  /// **'₱ per {unit}'**
  String per(Object? unit);

  /// No description provided for @perOneMonth.
  ///
  /// In en, this message translates to:
  /// **'/ 1 month'**
  String get perOneMonth;

  /// No description provided for @perThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'/ 3 months'**
  String get perThreeMonths;

  /// No description provided for @personalInformationStolenAccountsPasswordsOr.
  ///
  /// In en, this message translates to:
  /// **'Personal information, stolen accounts, passwords, or credentials.'**
  String get personalInformationStolenAccountsPasswordsOr;

  /// No description provided for @philippineMobileNumbersOnlyForExample.
  ///
  /// In en, this message translates to:
  /// **'Philippine mobile numbers only, for example 0917 123 4567.'**
  String get philippineMobileNumbersOnlyForExample;

  /// No description provided for @phoneNotSet.
  ///
  /// In en, this message translates to:
  /// **'Phone not set'**
  String get phoneNotSet;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @phoneNumber2.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber2;

  /// No description provided for @phoneVerificationIsNotAvailableRight.
  ///
  /// In en, this message translates to:
  /// **'Phone verification is not available right now. Please try again later.'**
  String get phoneVerificationIsNotAvailableRight;

  /// No description provided for @photoCoverPhotoTapForOptions.
  ///
  /// In en, this message translates to:
  /// **'Photo {index}, cover photo. Tap for options'**
  String photoCoverPhotoTapForOptions(Object? index);

  /// No description provided for @photoNotClearEnough.
  ///
  /// In en, this message translates to:
  /// **'Photo not clear enough'**
  String get photoNotClearEnough;

  /// No description provided for @photoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {count}'**
  String photoOf(Object? index, Object? count);

  /// No description provided for @photoOfYourId.
  ///
  /// In en, this message translates to:
  /// **'Photo of your ID'**
  String get photoOfYourId;

  /// No description provided for @photoPermissionIsOffEnableIt.
  ///
  /// In en, this message translates to:
  /// **'Photo permission is off. Enable it in Settings to choose a photo.'**
  String get photoPermissionIsOffEnableIt;

  /// No description provided for @photoTapForOptions.
  ///
  /// In en, this message translates to:
  /// **'Photo {index}. Tap for options'**
  String photoTapForOptions(Object? index);

  /// No description provided for @pickDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Pick date of birth'**
  String get pickDateOfBirth;

  /// No description provided for @pickItUpAtTheSeller.
  ///
  /// In en, this message translates to:
  /// **'Pick it up at the seller\'s place once it is ready.'**
  String get pickItUpAtTheSeller;

  /// No description provided for @pickUpAtStore.
  ///
  /// In en, this message translates to:
  /// **'Pick up at store'**
  String get pickUpAtStore;

  /// No description provided for @pickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get pickupPoint;

  /// No description provided for @pinnedOnTheMap.
  ///
  /// In en, this message translates to:
  /// **'Pinned on the map'**
  String get pinnedOnTheMap;

  /// No description provided for @placeFakeOrPrankOrders.
  ///
  /// In en, this message translates to:
  /// **'Place fake or prank orders.'**
  String get placeFakeOrPrankOrders;

  /// No description provided for @placeOnlyGenuineOrdersTheyIntend.
  ///
  /// In en, this message translates to:
  /// **'Place only genuine orders they intend to receive and pay for.'**
  String get placeOnlyGenuineOrdersTheyIntend;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrder;

  /// No description provided for @placeTheIdOnAPlain.
  ///
  /// In en, this message translates to:
  /// **'Place the ID on a plain, dark surface.'**
  String get placeTheIdOnAPlain;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @plan2.
  ///
  /// In en, this message translates to:
  /// **'Plan: {planName}'**
  String plan2(Object? planName);

  /// No description provided for @planASaleThatStartsAnd.
  ///
  /// In en, this message translates to:
  /// **'Plan a sale that starts and ends on its own.'**
  String get planASaleThatStartsAnd;

  /// No description provided for @planAmountPaidGcashReferenceReceipt.
  ///
  /// In en, this message translates to:
  /// **'Plan: {name}\nAmount paid: {amount}\nGCash reference: {reference}\nReceipt: Uploaded\nPaid to: {accountName} · {accountNumber}'**
  String planAmountPaidGcashReferenceReceipt(
    Object? name,
    Object? amount,
    Object? reference,
    Object? accountName,
    Object? accountNumber,
  );

  /// No description provided for @planDescriptionFree.
  ///
  /// In en, this message translates to:
  /// **'Basic selling features for beginner sellers.'**
  String get planDescriptionFree;

  /// No description provided for @planDescriptionPremium.
  ///
  /// In en, this message translates to:
  /// **'Ultimate tools and highest visibility for top sellers.'**
  String get planDescriptionPremium;

  /// No description provided for @planDescriptionPro.
  ///
  /// In en, this message translates to:
  /// **'Perfect for established sellers looking to scale.'**
  String get planDescriptionPro;

  /// No description provided for @planDescriptionTrial.
  ///
  /// In en, this message translates to:
  /// **'14 days for every new seller, once per account.'**
  String get planDescriptionTrial;

  /// No description provided for @planLabelBestForGrowing.
  ///
  /// In en, this message translates to:
  /// **'Best for Growing Sellers'**
  String get planLabelBestForGrowing;

  /// No description provided for @planLabelMostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get planLabelMostPopular;

  /// No description provided for @planPaidToYourRequestWill.
  ///
  /// In en, this message translates to:
  /// **'Plan: {name} ({priceLabel} {termLabel})\nPaid to: {accountName} · {accountNumber}\n\nYour request will be reviewed by an admin. The plan activates only after your payment is approved.'**
  String planPaidToYourRequestWill(
    Object? name,
    Object? priceLabel,
    Object? termLabel,
    Object? accountName,
    Object? accountNumber,
  );

  /// No description provided for @planUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plan unavailable'**
  String get planUnavailable;

  /// No description provided for @plansDoNotRenewAutomaticallyWhen.
  ///
  /// In en, this message translates to:
  /// **'Plans do not renew automatically. When the term ends, the account returns to Free.'**
  String get plansDoNotRenewAutomaticallyWhen;

  /// No description provided for @pleaseCheckAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Please check again later.'**
  String get pleaseCheckAgainLater;

  /// No description provided for @pleaseCheckTheInformationYouEntered.
  ///
  /// In en, this message translates to:
  /// **'Please check the information you entered and try again.'**
  String get pleaseCheckTheInformationYouEntered;

  /// No description provided for @pleaseChooseAQuantityBetween1.
  ///
  /// In en, this message translates to:
  /// **'Please choose a quantity between 1 and {maxQuantity}.'**
  String pleaseChooseAQuantityBetween1(Object? maxQuantity);

  /// No description provided for @pleaseChooseAValidPhoto.
  ///
  /// In en, this message translates to:
  /// **'Please choose a valid photo.'**
  String get pleaseChooseAValidPhoto;

  /// No description provided for @pleaseChooseAValidQuantityFor.
  ///
  /// In en, this message translates to:
  /// **'Please choose a valid quantity for {name}.'**
  String pleaseChooseAValidQuantityFor(Object? name);

  /// No description provided for @pleaseChooseAnAccountTypeBuyer.
  ///
  /// In en, this message translates to:
  /// **'Please choose an account type: Buyer or Seller.'**
  String get pleaseChooseAnAccountTypeBuyer;

  /// No description provided for @pleaseChooseYourDropOffSpot.
  ///
  /// In en, this message translates to:
  /// **'Please choose your drop-off spot on the map.'**
  String get pleaseChooseYourDropOffSpot;

  /// No description provided for @pleaseConfirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get pleaseConfirmYourPassword;

  /// No description provided for @pleaseEnterAPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password.'**
  String get pleaseEnterAPassword;

  /// No description provided for @pleaseEnterAValidBagsakPresyo.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Bagsak Presyo price'**
  String get pleaseEnterAValidBagsakPresyo;

  /// No description provided for @pleaseEnterAValidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get pleaseEnterAValidEmailAddress;

  /// No description provided for @pleaseEnterAValidEmailAddress2.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get pleaseEnterAValidEmailAddress2;

  /// No description provided for @pleaseEnterAValidPhilippineMobile.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Philippine mobile number.'**
  String get pleaseEnterAValidPhilippineMobile;

  /// No description provided for @pleaseEnterAValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid price'**
  String get pleaseEnterAValidPrice;

  /// No description provided for @pleaseEnterAValidPriceGreater.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid price greater than 0'**
  String get pleaseEnterAValidPriceGreater;

  /// No description provided for @pleaseEnterAValidStockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid stock quantity'**
  String get pleaseEnterAValidStockQuantity;

  /// No description provided for @pleaseEnterThe6DigitCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit code.'**
  String get pleaseEnterThe6DigitCode;

  /// No description provided for @pleaseEnterTheAmountYouPaid.
  ///
  /// In en, this message translates to:
  /// **'Please enter the amount you paid.'**
  String get pleaseEnterTheAmountYouPaid;

  /// No description provided for @pleaseEnterTheGcashReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter the GCash reference number.'**
  String get pleaseEnterTheGcashReferenceNumber;

  /// No description provided for @pleaseEnterYourCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password'**
  String get pleaseEnterYourCurrentPassword;

  /// No description provided for @pleaseEnterYourDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Please enter your date of birth'**
  String get pleaseEnterYourDateOfBirth;

  /// No description provided for @pleaseEnterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email.'**
  String get pleaseEnterYourEmail;

  /// No description provided for @pleaseEnterYourEmail2.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterYourEmail2;

  /// No description provided for @pleaseEnterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get pleaseEnterYourFullName;

  /// No description provided for @pleaseEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterYourName;

  /// No description provided for @pleaseEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get pleaseEnterYourPassword;

  /// No description provided for @pleaseEnterYourPassword2.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterYourPassword2;

  /// No description provided for @pleaseFillThisIn.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in'**
  String get pleaseFillThisIn;

  /// No description provided for @pleaseFinishThePhotoYouAlready.
  ///
  /// In en, this message translates to:
  /// **'Please finish the photo you already started.'**
  String get pleaseFinishThePhotoYouAlready;

  /// No description provided for @pleaseKeepItUnderCharacters.
  ///
  /// In en, this message translates to:
  /// **'Please keep it under {maxMessageLength} characters'**
  String pleaseKeepItUnderCharacters(Object? maxMessageLength);

  /// No description provided for @pleaseKeepTheAppOpenThis.
  ///
  /// In en, this message translates to:
  /// **'Please keep the app open. This can take up to a minute.'**
  String get pleaseKeepTheAppOpenThis;

  /// No description provided for @pleaseLogInAgainToGet.
  ///
  /// In en, this message translates to:
  /// **'Please log in again to get a new verification email.'**
  String get pleaseLogInAgainToGet;

  /// No description provided for @pleaseLogInAgainToSee.
  ///
  /// In en, this message translates to:
  /// **'Please log in again to see your reviews.'**
  String get pleaseLogInAgainToSee;

  /// No description provided for @pleaseLogInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Please log in to continue.'**
  String get pleaseLogInToContinue;

  /// No description provided for @pleaseLogInToContinueShopping.
  ///
  /// In en, this message translates to:
  /// **'Please log in to continue shopping.'**
  String get pleaseLogInToContinueShopping;

  /// No description provided for @pleaseLogOutAndLogIn.
  ///
  /// In en, this message translates to:
  /// **'Please log out and log in again, then verify your phone number.'**
  String get pleaseLogOutAndLogIn;

  /// No description provided for @pleaseProvideAClearerProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Please provide a clearer product photo.'**
  String get pleaseProvideAClearerProductPhoto;

  /// No description provided for @pleaseRequestANewCode.
  ///
  /// In en, this message translates to:
  /// **'Please request a new code.'**
  String get pleaseRequestANewCode;

  /// No description provided for @pleaseReviewOurPoliciesAndTerms.
  ///
  /// In en, this message translates to:
  /// **'Please review our policies and terms before using BagsakAni.'**
  String get pleaseReviewOurPoliciesAndTerms;

  /// No description provided for @pleaseSelectACategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get pleaseSelectACategory;

  /// No description provided for @pleaseSelectADeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery address.'**
  String get pleaseSelectADeliveryAddress;

  /// No description provided for @pleaseSelectAStarRatingBefore.
  ///
  /// In en, this message translates to:
  /// **'Please select a star rating before submitting.'**
  String get pleaseSelectAStarRatingBefore;

  /// No description provided for @pleaseSelectAUnit.
  ///
  /// In en, this message translates to:
  /// **'Please select a unit'**
  String get pleaseSelectAUnit;

  /// No description provided for @pleaseSelectAnOptionFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select an option first.'**
  String get pleaseSelectAnOptionFirst;

  /// No description provided for @pleaseSelectThePrimaryTypeOf.
  ///
  /// In en, this message translates to:
  /// **'Please select the primary type of produce.'**
  String get pleaseSelectThePrimaryTypeOf;

  /// No description provided for @pleaseSelectYourStoreLocationOn.
  ///
  /// In en, this message translates to:
  /// **'Please choose your pickup point on the map first.'**
  String get pleaseSelectYourStoreLocationOn;

  /// No description provided for @pleaseSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get pleaseSignInAgain;

  /// No description provided for @pleaseSignInToFollowThis.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to follow this shop.'**
  String get pleaseSignInToFollowThis;

  /// No description provided for @pleaseTakeAClearerPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Please take a clearer photo of the product.'**
  String get pleaseTakeAClearerPhotoOf;

  /// No description provided for @pleaseTickTheBoxToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please tick the box to confirm you understand.'**
  String get pleaseTickTheBoxToConfirm;

  /// No description provided for @pleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get pleaseTryAgain;

  /// No description provided for @pleaseTryAgain2.
  ///
  /// In en, this message translates to:
  /// **'Please try again'**
  String get pleaseTryAgain2;

  /// No description provided for @pleaseTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Please try again later.'**
  String get pleaseTryAgainLater;

  /// No description provided for @pleaseUploadAClearPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Please upload a clear photo of the product.'**
  String get pleaseUploadAClearPhotoOf;

  /// No description provided for @pleaseUploadYourGcashPaymentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Please upload your GCash payment receipt before submitting.'**
  String get pleaseUploadYourGcashPaymentReceipt;

  /// No description provided for @pleaseUploadYourPaymentReceiptFirst.
  ///
  /// In en, this message translates to:
  /// **'Please upload your payment receipt first.'**
  String get pleaseUploadYourPaymentReceiptFirst;

  /// No description provided for @pleaseVerifyAgain.
  ///
  /// In en, this message translates to:
  /// **'Please verify again'**
  String get pleaseVerifyAgain;

  /// No description provided for @pleaseVerifyYourEmailAddressTo.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address to continue.'**
  String get pleaseVerifyYourEmailAddressTo;

  /// No description provided for @pleaseVerifyYourEmailBeforeContinuing.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email before continuing. Open the link we email you, then tap \"Check verification\".'**
  String get pleaseVerifyYourEmailBeforeContinuing;

  /// No description provided for @pleaseWaitSecondsBeforeAskingFor.
  ///
  /// In en, this message translates to:
  /// **'Please wait {resendIn} seconds before asking for another code.'**
  String pleaseWaitSecondsBeforeAskingFor(Object? resendIn);

  /// No description provided for @policiesLegal.
  ///
  /// In en, this message translates to:
  /// **'Policies & Legal'**
  String get policiesLegal;

  /// No description provided for @poor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get poor;

  /// No description provided for @pornographicOrSexuallyExplicitProductsOr.
  ///
  /// In en, this message translates to:
  /// **'Pornographic or sexually explicit products or services.'**
  String get pornographicOrSexuallyExplicitProductsOr;

  /// No description provided for @possibleResults.
  ///
  /// In en, this message translates to:
  /// **'Possible results'**
  String get possibleResults;

  /// No description provided for @postReview.
  ///
  /// In en, this message translates to:
  /// **'Post review'**
  String get postReview;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCode;

  /// No description provided for @preOrder.
  ///
  /// In en, this message translates to:
  /// **'Pre-order'**
  String get preOrder;

  /// No description provided for @preOrderAwaitingHarvest.
  ///
  /// In en, this message translates to:
  /// **'Pre-order (awaiting harvest)'**
  String get preOrderAwaitingHarvest;

  /// No description provided for @preOrderNowShipsAfterHarvest.
  ///
  /// In en, this message translates to:
  /// **'Pre-order now. Ships after harvest.'**
  String get preOrderNowShipsAfterHarvest;

  /// No description provided for @preOrderQty.
  ///
  /// In en, this message translates to:
  /// **'Pre-order qty ({unit})'**
  String preOrderQty(Object? unit);

  /// No description provided for @preOrderUpcomingHarvest.
  ///
  /// In en, this message translates to:
  /// **'Pre-order / upcoming harvest'**
  String get preOrderUpcomingHarvest;

  /// No description provided for @premium399For90Days.
  ///
  /// In en, this message translates to:
  /// **'Premium — ₱399 for 90 days'**
  String get premium399For90Days;

  /// No description provided for @premiumIncludesScans.
  ///
  /// In en, this message translates to:
  /// **'{used} Premium includes {aiScans} scans {aiScanPeriod}.'**
  String premiumIncludesScans(
    Object? used,
    Object? aiScans,
    Object? aiScanPeriod,
  );

  /// No description provided for @premiumSellerBadgePlusEverythingIn.
  ///
  /// In en, this message translates to:
  /// **'Premium seller badge, plus everything in Pro.'**
  String get premiumSellerBadgePlusEverythingIn;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get preparing;

  /// No description provided for @previewNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Preview not available'**
  String get previewNotAvailable;

  /// No description provided for @priceIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Price is required'**
  String get priceIsRequired;

  /// No description provided for @priceOptional.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get priceOptional;

  /// No description provided for @pricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Price per unit'**
  String get pricePerUnit;

  /// No description provided for @pricesAreSetBySellersAn.
  ///
  /// In en, this message translates to:
  /// **'Prices are set by sellers. An order is subject to stock and to the seller preparing and fulfilling it.'**
  String get pricesAreSetBySellersAn;

  /// No description provided for @pricesStockAndStatisticsComeFrom.
  ///
  /// In en, this message translates to:
  /// **'Prices, stock and statistics come from live BagsakAni data. Anita can still make mistakes, so check important details.'**
  String get pricesStockAndStatisticsComeFrom;

  /// No description provided for @primaryTypeOfProduce.
  ///
  /// In en, this message translates to:
  /// **'Primary Type of Produce'**
  String get primaryTypeOfProduce;

  /// No description provided for @priorityListingPrioritySupport.
  ///
  /// In en, this message translates to:
  /// **'Priority listing & priority support'**
  String get priorityListingPrioritySupport;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get privacyAndSecurity;

  /// No description provided for @privacyConcerns.
  ///
  /// In en, this message translates to:
  /// **'Privacy concerns'**
  String get privacyConcerns;

  /// No description provided for @privacyContact.
  ///
  /// In en, this message translates to:
  /// **'Privacy contact'**
  String get privacyContact;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @pro99For30Days.
  ///
  /// In en, this message translates to:
  /// **'Pro — ₱99 for 30 days'**
  String get pro99For30Days;

  /// No description provided for @proIncludesScans.
  ///
  /// In en, this message translates to:
  /// **'{used} Pro includes {aiScans} scans {aiScanPeriod}.'**
  String proIncludesScans(Object? used, Object? aiScans, Object? aiScanPeriod);

  /// No description provided for @proTrial.
  ///
  /// In en, this message translates to:
  /// **'Pro Trial'**
  String get proTrial;

  /// No description provided for @proTrialActive.
  ///
  /// In en, this message translates to:
  /// **'Pro Trial Active'**
  String get proTrialActive;

  /// No description provided for @proTrialEnded.
  ///
  /// In en, this message translates to:
  /// **'Pro Trial Ended'**
  String get proTrialEnded;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @productAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product added successfully!'**
  String get productAddedSuccessfully;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get productDeleted;

  /// No description provided for @productDescriptionsPhotosPricesUnitsAnd.
  ///
  /// In en, this message translates to:
  /// **'Product descriptions, photos, prices, units and stock must be accurate and kept up to date.'**
  String get productDescriptionsPhotosPricesUnitsAnd;

  /// No description provided for @productLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Product Limit Reached'**
  String get productLimitReached;

  /// No description provided for @productLocationWhereProduceIsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get productLocationWhereProduceIsAvailable;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @productNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Product name is required'**
  String get productNameIsRequired;

  /// No description provided for @productOptions.
  ///
  /// In en, this message translates to:
  /// **'Product Options'**
  String get productOptions;

  /// No description provided for @productPhotos.
  ///
  /// In en, this message translates to:
  /// **'Product Photos'**
  String get productPhotos;

  /// No description provided for @productPublishedTryAgainFromEdit.
  ///
  /// In en, this message translates to:
  /// **'{error}\n\nYour product was published. You can try again from Edit Product.'**
  String productPublishedTryAgainFromEdit(Object? error);

  /// No description provided for @productSAreHiddenFromBuyers.
  ///
  /// In en, this message translates to:
  /// **'{productsOverLimit} product(s) are hidden from buyers because they exceed your plan. They are kept and come back when you upgrade.'**
  String productSAreHiddenFromBuyers(Object? productsOverLimit);

  /// No description provided for @productUndetected.
  ///
  /// In en, this message translates to:
  /// **'Product undetected'**
  String get productUndetected;

  /// No description provided for @productUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product updated successfully!'**
  String get productUpdatedSuccessfully;

  /// No description provided for @productViews.
  ///
  /// In en, this message translates to:
  /// **'Product views'**
  String get productViews;

  /// No description provided for @productViewsAddToCartVs.
  ///
  /// In en, this message translates to:
  /// **'Product views, add-to-cart vs orders, best sellers and peak buying hours.'**
  String get productViewsAddToCartVs;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @products2.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String products2(Object? count);

  /// No description provided for @productsListingsPhotosPricesStockUnits.
  ///
  /// In en, this message translates to:
  /// **'Products: listings, photos, prices, stock, units, categories and selling options.'**
  String get productsListingsPhotosPricesStockUnits;

  /// No description provided for @productsMakingFraudulentDeceptiveOrMedically.
  ///
  /// In en, this message translates to:
  /// **'Products making fraudulent, deceptive, or medically unsupported claims.'**
  String get productsMakingFraudulentDeceptiveOrMedically;

  /// No description provided for @productsOrServicesThatFacilitateProstitution.
  ///
  /// In en, this message translates to:
  /// **'Products or services that facilitate prostitution or human trafficking.'**
  String get productsOrServicesThatFacilitateProstitution;

  /// No description provided for @productsProhibitedFromSaleUnderApplicable.
  ///
  /// In en, this message translates to:
  /// **'Products prohibited from sale under applicable Philippine laws or regulations.'**
  String get productsProhibitedFromSaleUnderApplicable;

  /// No description provided for @productsSold.
  ///
  /// In en, this message translates to:
  /// **'Products sold'**
  String get productsSold;

  /// No description provided for @productsThatAreIllegalOrRestricted.
  ///
  /// In en, this message translates to:
  /// **'Products that are illegal or restricted under Philippine laws and regulations.'**
  String get productsThatAreIllegalOrRestricted;

  /// No description provided for @productsThatInfringeCopyrightsTrademarksPatents.
  ///
  /// In en, this message translates to:
  /// **'Products that infringe copyrights, trademarks, patents, or other intellectual-property rights.'**
  String get productsThatInfringeCopyrightsTrademarksPatents;

  /// No description provided for @productsYouAddWillShowUp.
  ///
  /// In en, this message translates to:
  /// **'Products you add will show up here.'**
  String get productsYouAddWillShowUp;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed.'**
  String get profilePhotoRemoved;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated.'**
  String get profilePhotoUpdated;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @prohibitedActivities.
  ///
  /// In en, this message translates to:
  /// **'Prohibited activities'**
  String get prohibitedActivities;

  /// No description provided for @prohibitedItems.
  ///
  /// In en, this message translates to:
  /// **'Prohibited items'**
  String get prohibitedItems;

  /// No description provided for @projectTeam.
  ///
  /// In en, this message translates to:
  /// **'Project team'**
  String get projectTeam;

  /// No description provided for @promote.
  ///
  /// In en, this message translates to:
  /// **'Promote {name}?'**
  String promote(Object? name);

  /// No description provided for @promote2.
  ///
  /// In en, this message translates to:
  /// **'Promote'**
  String get promote2;

  /// No description provided for @promoteFeature1EachPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Promote & Feature (1 each per month)'**
  String get promoteFeature1EachPerMonth;

  /// No description provided for @promoteFeature3EachPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Promote & Feature (3 each per month)'**
  String get promoteFeature3EachPerMonth;

  /// No description provided for @promoteFeatureProducts.
  ///
  /// In en, this message translates to:
  /// **'Promote / Feature products'**
  String get promoteFeatureProducts;

  /// No description provided for @promoteFeatureProductsAdvancedAnalyticsScheduled.
  ///
  /// In en, this message translates to:
  /// **'Promote & feature products, advanced analytics, scheduled sales'**
  String get promoteFeatureProductsAdvancedAnalyticsScheduled;

  /// No description provided for @promoteIt.
  ///
  /// In en, this message translates to:
  /// **'Promote it'**
  String get promoteIt;

  /// No description provided for @promoteProducts.
  ///
  /// In en, this message translates to:
  /// **'Promote products'**
  String get promoteProducts;

  /// No description provided for @promoted.
  ///
  /// In en, this message translates to:
  /// **'Promoted'**
  String get promoted;

  /// No description provided for @promoted2.
  ///
  /// In en, this message translates to:
  /// **'Promoted{until}'**
  String promoted2(Object? until);

  /// No description provided for @promotionalAndTrialAccessHasNo.
  ///
  /// In en, this message translates to:
  /// **'Promotional and trial access has no cash value and is not refundable.'**
  String get promotionalAndTrialAccessHasNo;

  /// No description provided for @promotionsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Promotions this month'**
  String get promotionsThisMonth;

  /// No description provided for @provideAShortDescriptionOfThe.
  ///
  /// In en, this message translates to:
  /// **'Provide a short description of the quality, organic status, and source of your crop.'**
  String get provideAShortDescriptionOfThe;

  /// No description provided for @provideAccurateProductNamesDescriptionsCategories.
  ///
  /// In en, this message translates to:
  /// **'Provide accurate product names, descriptions, categories, units, prices and quantities.'**
  String get provideAccurateProductNamesDescriptionsCategories;

  /// No description provided for @province.
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get province;

  /// No description provided for @publishProduct.
  ///
  /// In en, this message translates to:
  /// **'Publish Product'**
  String get publishProduct;

  /// No description provided for @publishWithThisCoverPhotoTo.
  ///
  /// In en, this message translates to:
  /// **'Publish with this cover photo to show \"Fresh & Verified\" to buyers for 24 hours.'**
  String get publishWithThisCoverPhotoTo;

  /// No description provided for @publishWithThisCoverPhotoTo2.
  ///
  /// In en, this message translates to:
  /// **'Publish with this cover photo to show \"{percentage}% {percentLabel}\" and \"Fresh & Verified\" to buyers for 24 hours.'**
  String publishWithThisCoverPhotoTo2(Object? percentage, Object? percentLabel);

  /// No description provided for @publishWithThisCoverPhotoTo3.
  ///
  /// In en, this message translates to:
  /// **'Publish with this cover photo to show \"{percentage}% {percentLabel}\" to buyers for 24 hours.'**
  String publishWithThisCoverPhotoTo3(Object? percentage, Object? percentLabel);

  /// No description provided for @putYourFarmOrStoreOn.
  ///
  /// In en, this message translates to:
  /// **'Put your farm or store on the BagsakAni map so buyers can discover your business.'**
  String get putYourFarmOrStoreOn;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'{provider} QR code'**
  String qrCode(Object? provider);

  /// No description provided for @qrCodeCouldNotBeLoaded.
  ///
  /// In en, this message translates to:
  /// **'QR code could not be loaded. Use the number above.'**
  String get qrCodeCouldNotBeLoaded;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty: {quantity}'**
  String qty(Object? quantity);

  /// No description provided for @qty2.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty2;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantitySold.
  ///
  /// In en, this message translates to:
  /// **'Quantity sold'**
  String get quantitySold;

  /// No description provided for @questionsAboutProductsStockAndPrices.
  ///
  /// In en, this message translates to:
  /// **'Questions about products, stock and prices.'**
  String get questionsAboutProductsStockAndPrices;

  /// No description provided for @ratingWithReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{average} ({count, plural, =1{1 review} other{{count} reviews}})'**
  String ratingWithReviewCount(Object? average, int count);

  /// No description provided for @readAccountDataRights.
  ///
  /// In en, this message translates to:
  /// **'Read Account & Data Rights'**
  String get readAccountDataRights;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @readyForMeetUp.
  ///
  /// In en, this message translates to:
  /// **'Ready for Meet-Up'**
  String get readyForMeetUp;

  /// No description provided for @readyForPickup.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get readyForPickup;

  /// No description provided for @readyToMeet.
  ///
  /// In en, this message translates to:
  /// **'Ready to meet'**
  String get readyToMeet;

  /// No description provided for @readyToScan.
  ///
  /// In en, this message translates to:
  /// **'Ready to scan.'**
  String get readyToScan;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {rejectionReason}'**
  String reason(Object? rejectionReason);

  /// No description provided for @reasonForBagsakPresyo.
  ///
  /// In en, this message translates to:
  /// **'Reason for Bagsak Presyo'**
  String get reasonForBagsakPresyo;

  /// No description provided for @recalledOrDangerouslyDefectiveProductsWhen.
  ///
  /// In en, this message translates to:
  /// **'Recalled or dangerously defective products when the seller is aware of the recall or defect.'**
  String get recalledOrDangerouslyDefectiveProductsWhen;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @receipt2.
  ///
  /// In en, this message translates to:
  /// **'Receipt: {hasReceipt}'**
  String receipt2(Object? hasReceipt);

  /// No description provided for @receiptAdded.
  ///
  /// In en, this message translates to:
  /// **'Receipt added'**
  String get receiptAdded;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @recentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent orders'**
  String get recentOrders;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference: {reference}'**
  String reference(Object? reference);

  /// No description provided for @referenceNo.
  ///
  /// In en, this message translates to:
  /// **'Reference no.'**
  String get referenceNo;

  /// No description provided for @referenceNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Reference number (optional)'**
  String get referenceNumberOptional;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshOrders.
  ///
  /// In en, this message translates to:
  /// **'Refresh orders'**
  String get refreshOrders;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get refreshStatus;

  /// No description provided for @refundRequests.
  ///
  /// In en, this message translates to:
  /// **'Refund requests'**
  String get refundRequests;

  /// No description provided for @refundRequestsMustBeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Refund requests must be sent to {supportEmail}. BagsakAni may ask for the GCash reference number and other payment details needed to verify the transaction.'**
  String refundRequestsMustBeSentTo(Object? supportEmail);

  /// No description provided for @refunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get refunds;

  /// No description provided for @refundsMayBeConsideredForDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Refunds may be considered for duplicate payments, incorrect charges, failed activation where payment was successfully received, or other verified technical or payment errors.'**
  String get refundsMayBeConsideredForDuplicate;

  /// No description provided for @registerAsABagsakaniSellerFirst.
  ///
  /// In en, this message translates to:
  /// **'Register as a BagsakAni seller first, then add your pickup point so buyers can find you.'**
  String get registerAsABagsakaniSellerFirst;

  /// No description provided for @registerAsABagsakaniSellerFirst2.
  ///
  /// In en, this message translates to:
  /// **'Register as a BagsakAni seller first, then set your pickup point so buyers can find you.'**
  String get registerAsABagsakaniSellerFirst2;

  /// No description provided for @registerAsSeller.
  ///
  /// In en, this message translates to:
  /// **'Register as Seller'**
  String get registerAsSeller;

  /// No description provided for @registeredBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Registered business name'**
  String get registeredBusinessName;

  /// No description provided for @rejectOrder.
  ///
  /// In en, this message translates to:
  /// **'Reject Order'**
  String get rejectOrder;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @rejected2.
  ///
  /// In en, this message translates to:
  /// **'REJECTED'**
  String get rejected2;

  /// No description provided for @removalOfListings.
  ///
  /// In en, this message translates to:
  /// **'Removal of listings'**
  String get removalOfListings;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeBanner.
  ///
  /// In en, this message translates to:
  /// **'Remove banner'**
  String get removeBanner;

  /// No description provided for @removeBanner2.
  ///
  /// In en, this message translates to:
  /// **'Remove banner?'**
  String get removeBanner2;

  /// No description provided for @removeCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove cover photo'**
  String get removeCoverPhoto;

  /// No description provided for @removeDocument.
  ///
  /// In en, this message translates to:
  /// **'Remove document'**
  String get removeDocument;

  /// No description provided for @removeFromMap.
  ///
  /// In en, this message translates to:
  /// **'Remove from Map'**
  String get removeFromMap;

  /// No description provided for @removeFromMap2.
  ///
  /// In en, this message translates to:
  /// **'Remove from Map?'**
  String get removeFromMap2;

  /// No description provided for @removeGcash.
  ///
  /// In en, this message translates to:
  /// **'Remove GCash?'**
  String get removeGcash;

  /// No description provided for @removeHatsSunglassesAndMasks.
  ///
  /// In en, this message translates to:
  /// **'Remove hats, sunglasses and masks.'**
  String get removeHatsSunglassesAndMasks;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @removePhoto2.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto2;

  /// No description provided for @removeThisOption.
  ///
  /// In en, this message translates to:
  /// **'Remove this option'**
  String get removeThisOption;

  /// No description provided for @removeTier.
  ///
  /// In en, this message translates to:
  /// **'Remove tier'**
  String get removeTier;

  /// No description provided for @removed.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String removed(Object? name);

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @renameConversation.
  ///
  /// In en, this message translates to:
  /// **'Rename conversation'**
  String get renameConversation;

  /// No description provided for @renewalReminders.
  ///
  /// In en, this message translates to:
  /// **'Renewal reminders'**
  String get renewalReminders;

  /// No description provided for @renews.
  ///
  /// In en, this message translates to:
  /// **'renews {resets}'**
  String renews(Object? resets);

  /// No description provided for @repeatedlyOrderAndFailToShow.
  ///
  /// In en, this message translates to:
  /// **'Repeatedly order and fail to show up or pay.'**
  String get repeatedlyOrderAndFailToShow;

  /// No description provided for @replaceTheCoverPhotoAboveWith.
  ///
  /// In en, this message translates to:
  /// **'Replace the cover photo above with a clear photo of the product, save, then analyze again.'**
  String get replaceTheCoverPhotoAboveWith;

  /// No description provided for @reportAnyoneAskingForPaymentOutside.
  ///
  /// In en, this message translates to:
  /// **'Report anyone asking for payment outside an order to BagsakAni support.'**
  String get reportAnyoneAskingForPaymentOutside;

  /// No description provided for @reportSuspiciousListingsMessagesOrSellers.
  ///
  /// In en, this message translates to:
  /// **'Report suspicious listings, messages or sellers to BagsakAni support.'**
  String get reportSuspiciousListingsMessagesOrSellers;

  /// No description provided for @republicOfThePhilippines.
  ///
  /// In en, this message translates to:
  /// **'Republic of the Philippines'**
  String get republicOfThePhilippines;

  /// No description provided for @requestANewCode.
  ///
  /// In en, this message translates to:
  /// **'Request a new code'**
  String get requestANewCode;

  /// No description provided for @requestNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Request Not Approved'**
  String get requestNotApproved;

  /// No description provided for @requestSentWaitingForAdminApproval.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Waiting for admin approval.'**
  String get requestSentWaitingForAdminApproval;

  /// No description provided for @requestSentWaitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Waiting for approval.'**
  String get requestSentWaitingForApproval;

  /// No description provided for @requestingApprovalAndActivation.
  ///
  /// In en, this message translates to:
  /// **'Requesting, approval and activation'**
  String get requestingApprovalAndActivation;

  /// No description provided for @requiredUploadAScreenshotOfThe.
  ///
  /// In en, this message translates to:
  /// **'Required. Upload a screenshot of the receipt GCash shows after you pay.'**
  String get requiredUploadAScreenshotOfThe;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @resendCodeInS.
  ///
  /// In en, this message translates to:
  /// **'Resend Code in {resendIn}s'**
  String resendCodeInS(Object? resendIn);

  /// No description provided for @resendCodeS.
  ///
  /// In en, this message translates to:
  /// **'Resend Code ({cooldown}s)'**
  String resendCodeS(Object? cooldown);

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendEmail;

  /// No description provided for @resendEmailS.
  ///
  /// In en, this message translates to:
  /// **'Resend email ({cooldown}s)'**
  String resendEmailS(Object? cooldown);

  /// No description provided for @resendVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get resendVerificationEmail;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordByEmail.
  ///
  /// In en, this message translates to:
  /// **'Reset password by email'**
  String get resetPasswordByEmail;

  /// No description provided for @resetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetYourPassword;

  /// No description provided for @responseTime.
  ///
  /// In en, this message translates to:
  /// **'Response time'**
  String get responseTime;

  /// No description provided for @resubmissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Resubmission required'**
  String get resubmissionRequired;

  /// No description provided for @resultsCanBeWrongBecauseOf.
  ///
  /// In en, this message translates to:
  /// **'Results can be wrong because of image quality, lighting, angle, background, or the product\'s condition.'**
  String get resultsCanBeWrongBecauseOf;

  /// No description provided for @resumeSharing.
  ///
  /// In en, this message translates to:
  /// **'Resume Sharing'**
  String get resumeSharing;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @reviewPhotosMustBeYourOwn.
  ///
  /// In en, this message translates to:
  /// **'Review photos must be your own and relate to the order.'**
  String get reviewPhotosMustBeYourOwn;

  /// No description provided for @reviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Review saved'**
  String get reviewSaved;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @reviews2.
  ///
  /// In en, this message translates to:
  /// **'{reviewCount} reviews'**
  String reviews2(Object? reviewCount);

  /// No description provided for @reviewsAndChatMessagesYouSent.
  ///
  /// In en, this message translates to:
  /// **'Reviews and chat messages you sent, shown as \"Deleted user\", so the other person keeps their history.'**
  String get reviewsAndChatMessagesYouSent;

  /// No description provided for @reviewsCanOnlyBeWrittenFor.
  ///
  /// In en, this message translates to:
  /// **'Reviews can only be written for a completed order, once per seller per order.'**
  String get reviewsCanOnlyBeWrittenFor;

  /// No description provided for @reviewsFromYourBuyersWillShow.
  ///
  /// In en, this message translates to:
  /// **'Reviews from your buyers will show up here.'**
  String get reviewsFromYourBuyersWillShow;

  /// No description provided for @reviewsMustDescribeYourGenuineExperience.
  ///
  /// In en, this message translates to:
  /// **'Reviews must describe your genuine experience.'**
  String get reviewsMustDescribeYourGenuineExperience;

  /// No description provided for @reviewsRatingsPolicy.
  ///
  /// In en, this message translates to:
  /// **'Reviews & Ratings Policy'**
  String get reviewsRatingsPolicy;

  /// No description provided for @reviewsRatingsWrittenReviewsAndReview.
  ///
  /// In en, this message translates to:
  /// **'Reviews: ratings, written reviews and review photos.'**
  String get reviewsRatingsWrittenReviewsAndReview;

  /// No description provided for @riceGrains.
  ///
  /// In en, this message translates to:
  /// **'Rice & Grains'**
  String get riceGrains;

  /// No description provided for @rootCrops.
  ///
  /// In en, this message translates to:
  /// **'Root Crops'**
  String get rootCrops;

  /// No description provided for @rsbsaGovId.
  ///
  /// In en, this message translates to:
  /// **'RSBSA / Gov ID'**
  String get rsbsaGovId;

  /// No description provided for @saleScheduledItWillStartAnd.
  ///
  /// In en, this message translates to:
  /// **'Sale scheduled. It will start and end automatically.'**
  String get saleScheduledItWillStartAnd;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @salesReport.
  ///
  /// In en, this message translates to:
  /// **'Sales Report'**
  String get salesReport;

  /// No description provided for @salesStoreAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Sales & Store Analytics'**
  String get salesStoreAnalytics;

  /// No description provided for @salesSummary.
  ///
  /// In en, this message translates to:
  /// **'Sales summary'**
  String get salesSummary;

  /// No description provided for @salesSummaryForEveryoneViewsCarts.
  ///
  /// In en, this message translates to:
  /// **'Sales summary for everyone; views, carts and peak hours on Pro.'**
  String get salesSummaryForEveryoneViewsCarts;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @save2.
  ///
  /// In en, this message translates to:
  /// **'Save {unit}'**
  String save2(Object? unit);

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save address'**
  String get saveAddress;

  /// No description provided for @saveBanner.
  ///
  /// In en, this message translates to:
  /// **'Save banner'**
  String get saveBanner;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saveShopLocation.
  ///
  /// In en, this message translates to:
  /// **'Save pickup point'**
  String get saveShopLocation;

  /// No description provided for @saveStoreLocation.
  ///
  /// In en, this message translates to:
  /// **'Save pickup point'**
  String get saveStoreLocation;

  /// No description provided for @saveYourGcashReceipt.
  ///
  /// In en, this message translates to:
  /// **'Save your GCash receipt.'**
  String get saveYourGcashReceipt;

  /// No description provided for @saveYourPhotoChangesFirstThe.
  ///
  /// In en, this message translates to:
  /// **'Save your photo changes first — the AI checks the saved cover photo.'**
  String get saveYourPhotoChangesFirstThe;

  /// No description provided for @savedAddressesCartLocationSavedPayment.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses, cart, location, saved payment methods, notifications and the shops you follow.'**
  String get savedAddressesCartLocationSavedPayment;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saving2.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving2;

  /// No description provided for @savingBanner.
  ///
  /// In en, this message translates to:
  /// **'Saving banner…'**
  String get savingBanner;

  /// No description provided for @savingYourVerifiedNumber.
  ///
  /// In en, this message translates to:
  /// **'Saving your verified number…'**
  String get savingYourVerifiedNumber;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'{savings} savings'**
  String savings(Object? savings);

  /// No description provided for @scamBuyersAskForPaymentOutside.
  ///
  /// In en, this message translates to:
  /// **'Scam buyers, ask for payment outside the agreed order, or change the price after an order is placed.'**
  String get scamBuyersAskForPaymentOutside;

  /// No description provided for @scamsPhishingLinksOrRequestsFor.
  ///
  /// In en, this message translates to:
  /// **'Scams, phishing links or requests for passwords or one-time codes.'**
  String get scamsPhishingLinksOrRequestsFor;

  /// No description provided for @scanFreshness.
  ///
  /// In en, this message translates to:
  /// **'Scan Freshness'**
  String get scanFreshness;

  /// No description provided for @scanPeriodDuringTrial.
  ///
  /// In en, this message translates to:
  /// **'during the trial'**
  String get scanPeriodDuringTrial;

  /// No description provided for @scanPeriodPer3Months.
  ///
  /// In en, this message translates to:
  /// **'per 3 months'**
  String get scanPeriodPer3Months;

  /// No description provided for @scanPeriodPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get scanPeriodPerMonth;

  /// No description provided for @scanTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Scan timed out'**
  String get scanTimedOut;

  /// No description provided for @scannedOn.
  ///
  /// In en, this message translates to:
  /// **'Scanned on: {scannedAt}'**
  String scannedOn(Object? scannedAt);

  /// No description provided for @scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// No description provided for @scanningProduct.
  ///
  /// In en, this message translates to:
  /// **'Scanning product...'**
  String get scanningProduct;

  /// No description provided for @scans.
  ///
  /// In en, this message translates to:
  /// **'{limit} scans {aiScanPeriodLabel}'**
  String scans(Object? limit, Object? aiScanPeriodLabel);

  /// No description provided for @scansRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} / {limit} scans remaining'**
  String scansRemaining(Object? remaining, Object? limit);

  /// No description provided for @scheduleDiscountsThatStartAndEnd.
  ///
  /// In en, this message translates to:
  /// **'Schedule discounts that start and end automatically, and notify buyers when they begin.'**
  String get scheduleDiscountsThatStartAndEnd;

  /// No description provided for @scheduleSale.
  ///
  /// In en, this message translates to:
  /// **'Schedule sale'**
  String get scheduleSale;

  /// No description provided for @scheduledBagsakPresyo.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Bagsak Presyo'**
  String get scheduledBagsakPresyo;

  /// No description provided for @scheduledBagsakPresyoSale.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Bagsak Presyo sale'**
  String get scheduledBagsakPresyoSale;

  /// No description provided for @scheduledBagsakPresyoSales.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Bagsak Presyo sales'**
  String get scheduledBagsakPresyoSales;

  /// No description provided for @scheduledSales.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Sales'**
  String get scheduledSales;

  /// No description provided for @screenshotOfTheGcashReceiptJpg.
  ///
  /// In en, this message translates to:
  /// **'Screenshot of the GCash receipt (JPG, PNG or WEBP, under 5MB)'**
  String get screenshotOfTheGcashReceiptJpg;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchFollowers.
  ///
  /// In en, this message translates to:
  /// **'Search followers'**
  String get searchFollowers;

  /// No description provided for @searchFollowing.
  ///
  /// In en, this message translates to:
  /// **'Search following'**
  String get searchFollowing;

  /// No description provided for @searchForYourShopTapUse.
  ///
  /// In en, this message translates to:
  /// **'Search for your shop, tap \"Use My Location\", or tap the map where your shop is.'**
  String get searchForYourShopTapUse;

  /// No description provided for @searchHelp.
  ///
  /// In en, this message translates to:
  /// **'Search help'**
  String get searchHelp;

  /// No description provided for @searchMyProducts.
  ///
  /// In en, this message translates to:
  /// **'Search my products'**
  String get searchMyProducts;

  /// No description provided for @searchOrders.
  ///
  /// In en, this message translates to:
  /// **'Search orders'**
  String get searchOrders;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchProducts;

  /// No description provided for @searchStoresNearYou.
  ///
  /// In en, this message translates to:
  /// **'Search stores near you...'**
  String get searchStoresNearYou;

  /// No description provided for @secondaryFarm.
  ///
  /// In en, this message translates to:
  /// **'Secondary farm'**
  String get secondaryFarm;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @securityStatus.
  ///
  /// In en, this message translates to:
  /// **'Security status'**
  String get securityStatus;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @seeAllReviews.
  ///
  /// In en, this message translates to:
  /// **'See all {reviewCount} reviews'**
  String seeAllReviews(Object? reviewCount);

  /// No description provided for @seeMyShopAsBuyersDo.
  ///
  /// In en, this message translates to:
  /// **'See my shop as buyers do'**
  String get seeMyShopAsBuyersDo;

  /// No description provided for @selectACategory.
  ///
  /// In en, this message translates to:
  /// **'Select a category'**
  String get selectACategory;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all ({count})'**
  String selectAll(Object? count);

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @selectDeliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Delivery Location'**
  String get selectDeliveryLocation;

  /// No description provided for @selectFree.
  ///
  /// In en, this message translates to:
  /// **'Select Free'**
  String get selectFree;

  /// No description provided for @selectHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Select harvest date'**
  String get selectHarvestDate;

  /// No description provided for @selectItemsToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Select items to checkout'**
  String get selectItemsToCheckout;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @selectLocationOnMap.
  ///
  /// In en, this message translates to:
  /// **'Select Location on Map'**
  String get selectLocationOnMap;

  /// No description provided for @selectManually.
  ///
  /// In en, this message translates to:
  /// **'Select Manually'**
  String get selectManually;

  /// No description provided for @selectProduceType.
  ///
  /// In en, this message translates to:
  /// **'Select produce type'**
  String get selectProduceType;

  /// No description provided for @selectStoreLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose your pickup point'**
  String get selectStoreLocation;

  /// No description provided for @selectTheCategoryThatBestDescribes.
  ///
  /// In en, this message translates to:
  /// **'Select the category that best describes your farm or store.'**
  String get selectTheCategoryThatBestDescribes;

  /// No description provided for @selectUnit.
  ///
  /// In en, this message translates to:
  /// **'Select unit'**
  String get selectUnit;

  /// No description provided for @selectVerificationDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Select Verification Document Type'**
  String get selectVerificationDocumentType;

  /// No description provided for @selectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected Location'**
  String get selectedLocation;

  /// No description provided for @selfie.
  ///
  /// In en, this message translates to:
  /// **'Selfie'**
  String get selfie;

  /// No description provided for @selfieMatched.
  ///
  /// In en, this message translates to:
  /// **'Selfie matched'**
  String get selfieMatched;

  /// No description provided for @selfieMatchesYourId.
  ///
  /// In en, this message translates to:
  /// **'Selfie matches your ID'**
  String get selfieMatchesYourId;

  /// No description provided for @sellSurplusFast.
  ///
  /// In en, this message translates to:
  /// **'Sell Surplus Fast'**
  String get sellSurplusFast;

  /// No description provided for @sellYourHarvestStraightToBuyers.
  ///
  /// In en, this message translates to:
  /// **'Sell your harvest straight to buyers in the 4th District of Iloilo.'**
  String get sellYourHarvestStraightToBuyers;

  /// No description provided for @sellYourProductsOnBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Sell your products on BagsakAni'**
  String get sellYourProductsOnBagsakani;

  /// No description provided for @seller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get seller;

  /// No description provided for @sellerApplication.
  ///
  /// In en, this message translates to:
  /// **'Seller application'**
  String get sellerApplication;

  /// No description provided for @sellerApplicationNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Seller application not approved'**
  String get sellerApplicationNotApproved;

  /// No description provided for @sellerApplicationSubmittedAwaitingAdminVerification.
  ///
  /// In en, this message translates to:
  /// **'Seller application submitted! Awaiting admin verification.'**
  String get sellerApplicationSubmittedAwaitingAdminVerification;

  /// No description provided for @sellerApprovalPending.
  ///
  /// In en, this message translates to:
  /// **'Seller approval pending'**
  String get sellerApprovalPending;

  /// No description provided for @sellerInformationShopNameOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Seller information: shop name, owner name, seller type, produce type, contact number, shop address, barangay, map pin, opening hours, delivery settings, shop photos, and the verification document and ID/permit number you submit when applying.'**
  String get sellerInformationShopNameOwnerName;

  /// No description provided for @sellerMode.
  ///
  /// In en, this message translates to:
  /// **'Seller Mode'**
  String get sellerMode;

  /// No description provided for @sellerPlan.
  ///
  /// In en, this message translates to:
  /// **'Seller plan'**
  String get sellerPlan;

  /// No description provided for @sellerPlansChoosePro99For.
  ///
  /// In en, this message translates to:
  /// **'Seller plans: choose Pro (₱99 for 30 days) or Premium (₱399 for 90 days), view the GCash details, pay, then enter the GCash reference number and the amount paid, attach the receipt and submit.'**
  String get sellerPlansChoosePro99For;

  /// No description provided for @sellerPlansLimitsApprovalAndExpiry.
  ///
  /// In en, this message translates to:
  /// **'Seller plans, limits, approval and expiry.'**
  String get sellerPlansLimitsApprovalAndExpiry;

  /// No description provided for @sellerPlansProAndPremiumAnd.
  ///
  /// In en, this message translates to:
  /// **'Seller plans (Pro and Premium) and paid buyer plans are paid through GCash. The app does not charge cards or e-wallets directly.'**
  String get sellerPlansProAndPremiumAnd;

  /// No description provided for @sellerPolicy.
  ///
  /// In en, this message translates to:
  /// **'Seller Policy'**
  String get sellerPolicy;

  /// No description provided for @sellerProfile.
  ///
  /// In en, this message translates to:
  /// **'Seller Profile'**
  String get sellerProfile;

  /// No description provided for @sellerRegistrationVerification.
  ///
  /// In en, this message translates to:
  /// **'Seller Registration & Verification'**
  String get sellerRegistrationVerification;

  /// No description provided for @sellerResponsibility.
  ///
  /// In en, this message translates to:
  /// **'Seller responsibility'**
  String get sellerResponsibility;

  /// No description provided for @sellerTools.
  ///
  /// In en, this message translates to:
  /// **'Seller Tools'**
  String get sellerTools;

  /// No description provided for @sellerTools2.
  ///
  /// In en, this message translates to:
  /// **'Seller tools'**
  String get sellerTools2;

  /// No description provided for @sellerVerification.
  ///
  /// In en, this message translates to:
  /// **'Seller Verification'**
  String get sellerVerification;

  /// No description provided for @sellerVerificationIsAvailableOnceYour.
  ///
  /// In en, this message translates to:
  /// **'Seller verification is available once your seller application is active.'**
  String get sellerVerificationIsAvailableOnceYour;

  /// No description provided for @sellerVerificationWasNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Seller verification was not approved.'**
  String get sellerVerificationWasNotApproved;

  /// No description provided for @sellersApplyThroughBecomeASeller.
  ///
  /// In en, this message translates to:
  /// **'Sellers apply through \"Become a Seller\". An application is Pending until it is reviewed, then Approved or Rejected. Only approved sellers can list products.'**
  String get sellersApplyThroughBecomeASeller;

  /// No description provided for @sellersAreResponsibleForAnyApplicable.
  ///
  /// In en, this message translates to:
  /// **'Sellers are responsible for any applicable payment, delivery or third-party charges that may apply to a transaction.'**
  String get sellersAreResponsibleForAnyApplicable;

  /// No description provided for @sellersAreResponsibleForMakingSure.
  ///
  /// In en, this message translates to:
  /// **'Sellers are responsible for making sure their products are legal, safe and accurately described, and for any permits their products need.'**
  String get sellersAreResponsibleForMakingSure;

  /// No description provided for @sellersCanEditShopDetailsIn.
  ///
  /// In en, this message translates to:
  /// **'Sellers can edit shop details in their seller profile.'**
  String get sellersCanEditShopDetailsIn;

  /// No description provided for @sellersCanScanAProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Sellers can scan a product photo. The photo is analysed by an AI model (Google Gemini), which first checks that a product is visible, then estimates its visible freshness from the image.'**
  String get sellersCanScanAProductPhoto;

  /// No description provided for @sellersMust.
  ///
  /// In en, this message translates to:
  /// **'Sellers must'**
  String get sellersMust;

  /// No description provided for @sellersMustNot.
  ///
  /// In en, this message translates to:
  /// **'Sellers must not'**
  String get sellersMustNot;

  /// No description provided for @sellersShopDetailsShopPhotosStore.
  ///
  /// In en, this message translates to:
  /// **'Sellers: shop details, shop photos, store locations and the uploaded verification ID. Your listings are hidden and the shop is closed.'**
  String get sellersShopDetailsShopPhotosStore;

  /// No description provided for @sellersTheResultOfIdentityChecks.
  ///
  /// In en, this message translates to:
  /// **'Sellers: the result of identity checks, kept in hashed form to prevent fraud.'**
  String get sellersTheResultOfIdentityChecks;

  /// No description provided for @sellingIllegalUnsafeCounterfeitOrMisrepresented.
  ///
  /// In en, this message translates to:
  /// **'Selling illegal, unsafe, counterfeit or misrepresented products.'**
  String get sellingIllegalUnsafeCounterfeitOrMisrepresented;

  /// No description provided for @sellingRequiresAnApprovedSellerApplication.
  ///
  /// In en, this message translates to:
  /// **'Selling requires an approved seller application.'**
  String get sellingRequiresAnApprovedSellerApplication;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @sendAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get sendAPhoto;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCode;

  /// No description provided for @sendExactlyTo.
  ///
  /// In en, this message translates to:
  /// **'Send exactly {expected} to'**
  String sendExactlyTo(Object? expected);

  /// No description provided for @sendExactlyToTheGcashAccount.
  ///
  /// In en, this message translates to:
  /// **'Send exactly {expected} to the GCash account shown below.'**
  String sendExactlyToTheGcashAccount(Object? expected);

  /// No description provided for @sendExactlyToThisAccountThen.
  ///
  /// In en, this message translates to:
  /// **'Send exactly {priceLabel} to this {provider} account, then take a screenshot of the confirmation.'**
  String sendExactlyToThisAccountThen(Object? priceLabel, Object? provider);

  /// No description provided for @sendForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Send for delivery'**
  String get sendForDelivery;

  /// No description provided for @sendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send photo'**
  String get sendPhoto;

  /// No description provided for @sendVia.
  ///
  /// In en, this message translates to:
  /// **'Send {priceLabel} via {provider}'**
  String sendVia(Object? priceLabel, Object? provider);

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @sentAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Sent a photo'**
  String get sentAPhoto;

  /// No description provided for @sentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent on'**
  String get sentOn;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @serverErrorWhileCreatingConversationPlease.
  ///
  /// In en, this message translates to:
  /// **'Server error while creating conversation. Please try again.'**
  String get serverErrorWhileCreatingConversationPlease;

  /// No description provided for @session.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get session;

  /// No description provided for @setABagsakPresyoPriceLower.
  ///
  /// In en, this message translates to:
  /// **'Set a Bagsak Presyo price lower than the regular price ({price}).'**
  String setABagsakPresyoPriceLower(Object? price);

  /// No description provided for @setHowMuchBuyersCanPre.
  ///
  /// In en, this message translates to:
  /// **'Set how much buyers can pre-order.'**
  String get setHowMuchBuyersCanPre;

  /// No description provided for @setMeetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Set meeting place'**
  String get setMeetingPlace;

  /// No description provided for @setOfferExpiryDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Set offer expiry date (optional)'**
  String get setOfferExpiryDateOptional;

  /// No description provided for @setShopLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your pickup point'**
  String get setShopLocation;

  /// No description provided for @setTheExpectedHarvestDateFor.
  ///
  /// In en, this message translates to:
  /// **'Set the expected harvest date for the pre-order.'**
  String get setTheExpectedHarvestDateFor;

  /// No description provided for @setWhereYourProduceIsTap.
  ///
  /// In en, this message translates to:
  /// **'Set your pickup point: tap \"Use Current Location\" at the place, or choose your town.'**
  String get setWhereYourProduceIsTap;

  /// No description provided for @setYourOwnPricesAndSell.
  ///
  /// In en, this message translates to:
  /// **'Set your own prices and sell directly to buyers, with no middleman in between.'**
  String get setYourOwnPricesAndSell;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @shareLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Share Live Location'**
  String get shareLiveLocation;

  /// No description provided for @shareMyLiveLocationWhileI.
  ///
  /// In en, this message translates to:
  /// **'Share my live location while I travel'**
  String get shareMyLiveLocationWhileI;

  /// No description provided for @sharingIsOnButThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Sharing is on but this phone is not sending your location.'**
  String get sharingIsOnButThisPhone;

  /// No description provided for @sharingProductOrOrderPhotos.
  ///
  /// In en, this message translates to:
  /// **'Sharing product or order photos.'**
  String get sharingProductOrOrderPhotos;

  /// No description provided for @sharingSensitivePersonalInformationThatThe.
  ///
  /// In en, this message translates to:
  /// **'Sharing sensitive personal information that the order does not need, such as ID numbers or bank details.'**
  String get sharingSensitivePersonalInformationThatThe;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @shopAddress.
  ///
  /// In en, this message translates to:
  /// **'Shop Address *'**
  String get shopAddress;

  /// No description provided for @shopLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get shopLocation;

  /// No description provided for @shopLocationMap.
  ///
  /// In en, this message translates to:
  /// **'Pickup point map'**
  String get shopLocationMap;

  /// No description provided for @shopLocationMap2.
  ///
  /// In en, this message translates to:
  /// **'Pickup point map'**
  String get shopLocationMap2;

  /// No description provided for @shopLocationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Pickup point not set'**
  String get shopLocationNotSet;

  /// No description provided for @shopLocationSavedBuyersCanNow.
  ///
  /// In en, this message translates to:
  /// **'Pickup point saved. Buyers can now find it on the map.'**
  String get shopLocationSavedBuyersCanNow;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopName;

  /// No description provided for @shopRating.
  ///
  /// In en, this message translates to:
  /// **'Shop Rating'**
  String get shopRating;

  /// No description provided for @showAllOrders.
  ///
  /// In en, this message translates to:
  /// **'Show all orders'**
  String get showAllOrders;

  /// No description provided for @showAllStores.
  ///
  /// In en, this message translates to:
  /// **'Show All Stores'**
  String get showAllStores;

  /// No description provided for @showBuyersThatBagsakaniHasChecked.
  ///
  /// In en, this message translates to:
  /// **'Show buyers that BagsakAni has checked who you are. It takes about 5 minutes.'**
  String get showBuyersThatBagsakaniHasChecked;

  /// No description provided for @showDistanceAndDirectionsToA.
  ///
  /// In en, this message translates to:
  /// **'Show distance and directions to a shop for pickup or meet-up.'**
  String get showDistanceAndDirectionsToA;

  /// No description provided for @showLabel.
  ///
  /// In en, this message translates to:
  /// **'Show {label}'**
  String showLabel(Object? label);

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @showMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Show My Location'**
  String get showMyLocation;

  /// No description provided for @showNearbySellersAndShopsOn.
  ///
  /// In en, this message translates to:
  /// **'Show nearby sellers and shops on the Nearby Stores map.'**
  String get showNearbySellersAndShopsOn;

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get showOnMap;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @showPasswords.
  ///
  /// In en, this message translates to:
  /// **'Show passwords'**
  String get showPasswords;

  /// No description provided for @shownToBuyersAsNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Shown to buyers as \"{percentage}% {label}\". Not enough for the \"Fresh & Verified\" badge.'**
  String shownToBuyersAsNotEnough(Object? percentage, Object? label);

  /// No description provided for @signInAgainToFollow.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to follow.'**
  String get signInAgainToFollow;

  /// No description provided for @signInAgainToUnfollow.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to unfollow.'**
  String get signInAgainToUnfollow;

  /// No description provided for @signInMethod.
  ///
  /// In en, this message translates to:
  /// **'Sign-in method'**
  String get signInMethod;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @sizeEG1kg.
  ///
  /// In en, this message translates to:
  /// **'Size (e.g. 1kg)'**
  String get sizeEG1kg;

  /// No description provided for @sold.
  ///
  /// In en, this message translates to:
  /// **'{p} sold'**
  String sold(Object? p);

  /// No description provided for @soldOrders.
  ///
  /// In en, this message translates to:
  /// **'{row} sold · {row2} orders'**
  String soldOrders(Object? row, Object? row2);

  /// No description provided for @soldOut.
  ///
  /// In en, this message translates to:
  /// **'{option} (sold out)'**
  String soldOut(Object? option);

  /// No description provided for @someDetailsCouldNotBeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Some details could not be confirmed against BagsakAni data.'**
  String get someDetailsCouldNotBeConfirmed;

  /// No description provided for @someOfTheInformationEnteredIs.
  ///
  /// In en, this message translates to:
  /// **'Some of the information entered is invalid. Please check and try again.'**
  String get someOfTheInformationEnteredIs;

  /// No description provided for @someVisibleLossOfFreshnessNot.
  ///
  /// In en, this message translates to:
  /// **'Some visible loss of freshness — not enough for the \"Fresh & Verified\" badge.'**
  String get someVisibleLossOfFreshnessNot;

  /// No description provided for @somethingIsWrongWithMyOrder.
  ///
  /// In en, this message translates to:
  /// **'Something is wrong with my order. What do I do?'**
  String get somethingIsWrongWithMyOrder;

  /// No description provided for @somethingWentWrongErrorPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong (error {statusCode}). Please try again.'**
  String somethingWentWrongErrorPleaseTry(Object? statusCode);

  /// No description provided for @somethingWentWrongOnOurSide.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again shortly.'**
  String get somethingWentWrongOnOurSide;

  /// No description provided for @somethingWentWrongPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrongPleaseTryAgain;

  /// No description provided for @somethingWentWrongWhileSubmittingYour.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while submitting your review. Please try again.'**
  String get somethingWentWrongWhileSubmittingYour;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @source2.
  ///
  /// In en, this message translates to:
  /// **'Source: {label}'**
  String source2(Object? label);

  /// No description provided for @spamOrUnrelatedAdvertising.
  ///
  /// In en, this message translates to:
  /// **'Spam or unrelated advertising.'**
  String get spamOrUnrelatedAdvertising;

  /// No description provided for @standInABrightPlaceFacing.
  ///
  /// In en, this message translates to:
  /// **'Stand in a bright place, facing the light.'**
  String get standInABrightPlaceFacing;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @startFreshnessScan.
  ///
  /// In en, this message translates to:
  /// **'Start Freshness Scan'**
  String get startFreshnessScan;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over?'**
  String get startOver;

  /// No description provided for @startOver2.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver2;

  /// No description provided for @startSellingYourFreshProduce.
  ///
  /// In en, this message translates to:
  /// **'Start Selling Your Fresh\nProduce'**
  String get startSellingYourFreshProduce;

  /// No description provided for @startShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get startShopping;

  /// No description provided for @startVerification.
  ///
  /// In en, this message translates to:
  /// **'Start verification'**
  String get startVerification;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get starting;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status: {statusLabel}'**
  String status(Object? statusLabel);

  /// No description provided for @status2.
  ///
  /// In en, this message translates to:
  /// **'Status: '**
  String get status2;

  /// No description provided for @status3.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status3;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Status: Active'**
  String get statusActive;

  /// No description provided for @statusPendingAdminApproval.
  ///
  /// In en, this message translates to:
  /// **'Status: Pending Admin Approval'**
  String get statusPendingAdminApproval;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Status: Rejected'**
  String get statusRejected;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {count}'**
  String stepOf(Object? current, Object? count);

  /// No description provided for @stillNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Still need help?'**
  String get stillNeedHelp;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock: {unit}'**
  String stock(Object? unit);

  /// No description provided for @stock2.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock2;

  /// No description provided for @stockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Stock Quantity'**
  String get stockQuantity;

  /// No description provided for @stockQuantityIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Stock quantity is required'**
  String get stockQuantityIsRequired;

  /// No description provided for @stolenGoodsOrGoodsThatThe.
  ///
  /// In en, this message translates to:
  /// **'Stolen goods or goods that the seller does not have the legal right to sell.'**
  String get stolenGoodsOrGoodsThatThe;

  /// No description provided for @stopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop Sharing'**
  String get stopSharing;

  /// No description provided for @storageAndProtection.
  ///
  /// In en, this message translates to:
  /// **'Storage and protection'**
  String get storageAndProtection;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @storeAnalyticsLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Store analytics (last 30 days)'**
  String get storeAnalyticsLast30Days;

  /// No description provided for @storeBanner.
  ///
  /// In en, this message translates to:
  /// **'Store banner'**
  String get storeBanner;

  /// No description provided for @storeBannerHoursDelivery.
  ///
  /// In en, this message translates to:
  /// **'Store banner, hours & delivery'**
  String get storeBannerHoursDelivery;

  /// No description provided for @storeBannerHoursDeliverySettings.
  ///
  /// In en, this message translates to:
  /// **'Store banner, hours & delivery settings'**
  String get storeBannerHoursDeliverySettings;

  /// No description provided for @storeCategory.
  ///
  /// In en, this message translates to:
  /// **'Store Category'**
  String get storeCategory;

  /// No description provided for @storeCustomization.
  ///
  /// In en, this message translates to:
  /// **'Store Customization'**
  String get storeCustomization;

  /// No description provided for @storeCustomization2.
  ///
  /// In en, this message translates to:
  /// **'Store customization'**
  String get storeCustomization2;

  /// No description provided for @storeDetails.
  ///
  /// In en, this message translates to:
  /// **'Store Details'**
  String get storeDetails;

  /// No description provided for @storeHoursAreAProFeature.
  ///
  /// In en, this message translates to:
  /// **'Store hours are a Pro feature. Your store and its map location save on any plan.'**
  String get storeHoursAreAProFeature;

  /// No description provided for @storeInformation.
  ///
  /// In en, this message translates to:
  /// **'Store Information'**
  String get storeInformation;

  /// No description provided for @storeLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup point'**
  String get storeLocation;

  /// No description provided for @storeLocations.
  ///
  /// In en, this message translates to:
  /// **'Store Locations'**
  String get storeLocations;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Store Name *'**
  String get storeName;

  /// No description provided for @storePhoto.
  ///
  /// In en, this message translates to:
  /// **'Store Photo'**
  String get storePhoto;

  /// No description provided for @storePhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Store photo removed.'**
  String get storePhotoRemoved;

  /// No description provided for @storePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Store photo updated.'**
  String get storePhotoUpdated;

  /// No description provided for @storePickup.
  ///
  /// In en, this message translates to:
  /// **'Store Pickup'**
  String get storePickup;

  /// No description provided for @storeSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Store settings saved.'**
  String get storeSettingsSaved;

  /// No description provided for @straightLine.
  ///
  /// In en, this message translates to:
  /// **'{distanceKm} ({distanceSource}, straight line)'**
  String straightLine(Object? distanceKm, Object? distanceSource);

  /// No description provided for @straightLineGuide.
  ///
  /// In en, this message translates to:
  /// **'Straight-line guide, {distance}'**
  String straightLineGuide(Object? distance);

  /// No description provided for @strong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strong;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submitApplicationForReview.
  ///
  /// In en, this message translates to:
  /// **'Submit Application for Review'**
  String get submitApplicationForReview;

  /// No description provided for @submitNewPayment.
  ///
  /// In en, this message translates to:
  /// **'Submit New Payment'**
  String get submitNewPayment;

  /// No description provided for @submitPayment.
  ///
  /// In en, this message translates to:
  /// **'Submit payment?'**
  String get submitPayment;

  /// No description provided for @submitPayment2.
  ///
  /// In en, this message translates to:
  /// **'Submit Payment'**
  String get submitPayment2;

  /// No description provided for @submitSubscriptionRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit subscription request?'**
  String get submitSubscriptionRequest;

  /// No description provided for @submitSubscriptionRequest2.
  ///
  /// In en, this message translates to:
  /// **'Submit subscription request'**
  String get submitSubscriptionRequest2;

  /// No description provided for @submitThePaymentForAdminVerification.
  ///
  /// In en, this message translates to:
  /// **'Submit the payment for admin verification.'**
  String get submitThePaymentForAdminVerification;

  /// No description provided for @submitUpgradeRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit upgrade request?'**
  String get submitUpgradeRequest;

  /// No description provided for @submitUpgradeRequest2.
  ///
  /// In en, this message translates to:
  /// **'Submit upgrade request'**
  String get submitUpgradeRequest2;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submitted;

  /// No description provided for @submitted2.
  ///
  /// In en, this message translates to:
  /// **'Submitted: {submittedAt}'**
  String submitted2(Object? submittedAt);

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submitting;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @subscribeTo.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to {name}'**
  String subscribeTo(Object? name);

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @subscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Subscription Active'**
  String get subscriptionActive;

  /// No description provided for @subscriptionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Subscription Cancelled'**
  String get subscriptionCancelled;

  /// No description provided for @subscriptionExpired.
  ///
  /// In en, this message translates to:
  /// **'Subscription Expired'**
  String get subscriptionExpired;

  /// No description provided for @subscriptionPaymentsAreGenerallyNonRefundable.
  ///
  /// In en, this message translates to:
  /// **'Subscription payments are generally non-refundable once a subscription has been activated.'**
  String get subscriptionPaymentsAreGenerallyNonRefundable;

  /// No description provided for @subscriptionPaymentsAreNotAvailableRight.
  ///
  /// In en, this message translates to:
  /// **'Subscription payments are not available right now. Please try again later.'**
  String get subscriptionPaymentsAreNotAvailableRight;

  /// No description provided for @subscriptionPaymentsAreNotBeingAccepted.
  ///
  /// In en, this message translates to:
  /// **'Subscription payments are not being accepted right now. Please check back later.'**
  String get subscriptionPaymentsAreNotBeingAccepted;

  /// No description provided for @subscriptionPaymentsPausedTryLater.
  ///
  /// In en, this message translates to:
  /// **'Subscription payments are not being accepted right now. Please try again later.'**
  String get subscriptionPaymentsPausedTryLater;

  /// No description provided for @subscriptionPlans.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plans'**
  String get subscriptionPlans;

  /// No description provided for @subscriptionPolicy.
  ///
  /// In en, this message translates to:
  /// **'Subscription Policy'**
  String get subscriptionPolicy;

  /// No description provided for @subscriptionRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Subscription request cancelled.'**
  String get subscriptionRequestCancelled;

  /// No description provided for @subscriptionRequestSubmittedPendingAdminApproval.
  ///
  /// In en, this message translates to:
  /// **'Subscription request submitted. Pending admin approval.'**
  String get subscriptionRequestSubmittedPendingAdminApproval;

  /// No description provided for @subscriptionRequestsAndGcashPaymentRecords.
  ///
  /// In en, this message translates to:
  /// **'Subscription requests and GCash payment records, for accounting and disputes.'**
  String get subscriptionRequestsAndGcashPaymentRecords;

  /// No description provided for @subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptions;

  /// No description provided for @subscriptionsPlanRequestsThePaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions: plan requests, the payment method and any payment reference number you enter, and the approval status.'**
  String get subscriptionsPlanRequestsThePaymentMethod;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @suggestedProducts.
  ///
  /// In en, this message translates to:
  /// **'Suggested products'**
  String get suggestedProducts;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportEmail.
  ///
  /// In en, this message translates to:
  /// **'Support email'**
  String get supportEmail;

  /// No description provided for @supportHours.
  ///
  /// In en, this message translates to:
  /// **'Support hours'**
  String get supportHours;

  /// No description provided for @supportHoursWeUsuallyReply.
  ///
  /// In en, this message translates to:
  /// **'Support hours: {supportHours}. We usually reply {responseTime}.'**
  String supportHoursWeUsuallyReply(Object? supportHours, Object? responseTime);

  /// No description provided for @surplusQuantityOptional.
  ///
  /// In en, this message translates to:
  /// **'Surplus Quantity (optional)'**
  String get surplusQuantityOptional;

  /// No description provided for @suspensionAndTermination.
  ///
  /// In en, this message translates to:
  /// **'Suspension and termination'**
  String get suspensionAndTermination;

  /// No description provided for @switchToBuyerMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to Buyer Mode'**
  String get switchToBuyerMode;

  /// No description provided for @switchToDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to Dark Mode'**
  String get switchToDarkMode;

  /// No description provided for @switchToFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Switch to Free Plan?'**
  String get switchToFreePlan;

  /// No description provided for @switchToLightMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to Light Mode'**
  String get switchToLightMode;

  /// No description provided for @switchedToFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Switched to Free plan!'**
  String get switchedToFreePlan;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @takeAClearPhotoOfYour.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of your Farmer ID, Gov ID, or Barangay Cert'**
  String get takeAClearPhotoOfYour;

  /// No description provided for @takeAClearPhotoOfYour2.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of your DTI/SEC permit or Business Permit'**
  String get takeAClearPhotoOfYour2;

  /// No description provided for @takeANewPhotoOfMy.
  ///
  /// In en, this message translates to:
  /// **'Take a new photo of my ID'**
  String get takeANewPhotoOfMy;

  /// No description provided for @takeAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takeAPhoto;

  /// No description provided for @takeAPhoto2.
  ///
  /// In en, this message translates to:
  /// **'Take a Photo'**
  String get takeAPhoto2;

  /// No description provided for @takeAPhotoOfYourGovernment.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your government ID'**
  String get takeAPhotoOfYourGovernment;

  /// No description provided for @takeASelfie.
  ///
  /// In en, this message translates to:
  /// **'Take a selfie'**
  String get takeASelfie;

  /// No description provided for @takeASelfieSoWeCan.
  ///
  /// In en, this message translates to:
  /// **'Take a selfie so we can match it to your ID'**
  String get takeASelfieSoWeCan;

  /// No description provided for @takeOrChooseAPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Take or choose a photo of your product, then scan its visible freshness.'**
  String get takeOrChooseAPhotoOf;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @takePhoto2.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto2;

  /// No description provided for @takePhotoWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo with Camera'**
  String get takePhotoWithCamera;

  /// No description provided for @takeSelfie.
  ///
  /// In en, this message translates to:
  /// **'Take selfie'**
  String get takeSelfie;

  /// No description provided for @takeTheSelfieNowAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take the selfie now. A photo of a photo or a screen will not pass.'**
  String get takeTheSelfieNowAPhoto;

  /// No description provided for @tapAStarToRate.
  ///
  /// In en, this message translates to:
  /// **'Tap a star to rate'**
  String get tapAStarToRate;

  /// No description provided for @tapBelowWhenYouAreReady.
  ///
  /// In en, this message translates to:
  /// **'Tap below when you are ready. Your seller will see where to meet you.'**
  String get tapBelowWhenYouAreReady;

  /// No description provided for @tapChatOnAProductTo.
  ///
  /// In en, this message translates to:
  /// **'Tap Chat on a product to message its seller.'**
  String get tapChatOnAProductTo;

  /// No description provided for @tapOrdersInTheBottomBar.
  ///
  /// In en, this message translates to:
  /// **'Tap Orders in the bottom bar, then tap your order.'**
  String get tapOrdersInTheBottomBar;

  /// No description provided for @tapTheMapToPlaceYour.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to place your store, or drop a pin with \"Use My Location\".'**
  String get tapTheMapToPlaceYour;

  /// No description provided for @tapToCheckYourVerification.
  ///
  /// In en, this message translates to:
  /// **'Tap to check your verification'**
  String get tapToCheckYourVerification;

  /// No description provided for @tapToSnapAPhotoWith.
  ///
  /// In en, this message translates to:
  /// **'Tap to snap a photo with camera or choose from gallery.'**
  String get tapToSnapAPhotoWith;

  /// No description provided for @tapToUploadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload receipt'**
  String get tapToUploadReceipt;

  /// No description provided for @tellUsRightAwayIfYou.
  ///
  /// In en, this message translates to:
  /// **'Tell us right away if you believe your account was accessed without permission.'**
  String get tellUsRightAwayIfYou;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// No description provided for @termsConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsConditions;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'{star, plural, =1{1 star} other{{star} stars}} — {star2}'**
  String text(int star, Object? star2);

  /// No description provided for @text2.
  ///
  /// In en, this message translates to:
  /// **'{nearbyCount, plural, =1{1 store nearby} other{{nearbyCount} stores nearby}}'**
  String text2(int nearbyCount);

  /// No description provided for @thankYouReviewPosted.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Review posted'**
  String get thankYouReviewPosted;

  /// No description provided for @thankYouYourVerificationIsUnder.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your verification is under review.'**
  String get thankYouYourVerificationIsUnder;

  /// No description provided for @thatCodeIsNotCorrectLeft.
  ///
  /// In en, this message translates to:
  /// **'That code is not correct. {left, plural, =1{1 try} other{{left} tries}} left.'**
  String thatCodeIsNotCorrectLeft(int left);

  /// No description provided for @thatFileIsNotAValid.
  ///
  /// In en, this message translates to:
  /// **'That file is not a valid image. Please choose another.'**
  String get thatFileIsNotAValid;

  /// No description provided for @thatLocationCouldNotBeUsed.
  ///
  /// In en, this message translates to:
  /// **'That location could not be used. Please try again.'**
  String get thatLocationCouldNotBeUsed;

  /// No description provided for @thatPasswordIsNotCorrect.
  ///
  /// In en, this message translates to:
  /// **'That password is not correct.'**
  String get thatPasswordIsNotCorrect;

  /// No description provided for @thatPhotoCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'That photo could not be read. Please choose another.'**
  String get thatPhotoCouldNotBeRead;

  /// No description provided for @theAddressLookupTookTooLong.
  ///
  /// In en, this message translates to:
  /// **'The address lookup took too long. Please try again.'**
  String get theAddressLookupTookTooLong;

  /// No description provided for @theAiFreshnessScannerIsAn.
  ///
  /// In en, this message translates to:
  /// **'The AI Freshness Scanner is an assistance tool. Its result is NOT a guarantee that a product is safe to eat.'**
  String get theAiFreshnessScannerIsAn;

  /// No description provided for @theAssistantCouldNotAnswerRight.
  ///
  /// In en, this message translates to:
  /// **'The assistant could not answer right now. Please try again.'**
  String get theAssistantCouldNotAnswerRight;

  /// No description provided for @theAssistantSentAnUnexpectedReply.
  ///
  /// In en, this message translates to:
  /// **'The assistant sent an unexpected reply. Please try again.'**
  String get theAssistantSentAnUnexpectedReply;

  /// No description provided for @theBagsakaniNameLogoAndApp.
  ///
  /// In en, this message translates to:
  /// **'The BagsakAni name, logo and app belong to BagsakAni. You keep ownership of the photos and text you upload and allow BagsakAni to display them in the app to run the marketplace. Only upload content you own or have permission to use.'**
  String get theBagsakaniNameLogoAndApp;

  /// No description provided for @theBuyerHasNotSharedA.
  ///
  /// In en, this message translates to:
  /// **'The buyer has not shared a location yet.'**
  String get theBuyerHasNotSharedA;

  /// No description provided for @theBuyerHasNotSharedTheir.
  ///
  /// In en, this message translates to:
  /// **'The buyer has not shared their location yet.'**
  String get theBuyerHasNotSharedTheir;

  /// No description provided for @theChangesYouMadeToThis.
  ///
  /// In en, this message translates to:
  /// **'The changes you made to this product will be lost.'**
  String get theChangesYouMadeToThis;

  /// No description provided for @theCodeExpiresInMinutesCheck.
  ///
  /// In en, this message translates to:
  /// **'The code expires in {minutes} minutes. Check your spam folder if you don\'t see it.'**
  String theCodeExpiresInMinutesCheck(Object? minutes);

  /// No description provided for @theCodeHasExpiredPleaseRequest.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Please request a new code.'**
  String get theCodeHasExpiredPleaseRequest;

  /// No description provided for @theCurrentPasswordIsIncorrect.
  ///
  /// In en, this message translates to:
  /// **'The current password is incorrect.'**
  String get theCurrentPasswordIsIncorrect;

  /// No description provided for @theDetailsAndPhotosYouAdded.
  ///
  /// In en, this message translates to:
  /// **'The details and photos you added will be lost.'**
  String get theDetailsAndPhotosYouAdded;

  /// No description provided for @theFreeBuyerPlanNeedsNo.
  ///
  /// In en, this message translates to:
  /// **'The Free buyer plan needs no subscription.'**
  String get theFreeBuyerPlanNeedsNo;

  /// No description provided for @theFreshnessAssessmentReturnedAnUnexpected.
  ///
  /// In en, this message translates to:
  /// **'The freshness assessment returned an unexpected response. Please try again.'**
  String get theFreshnessAssessmentReturnedAnUnexpected;

  /// No description provided for @theFreshnessPercentageIsAnAi.
  ///
  /// In en, this message translates to:
  /// **'The freshness percentage is an AI-generated estimate, not a certified or scientifically verified assessment, and not a guarantee of product freshness.'**
  String get theFreshnessPercentageIsAnAi;

  /// No description provided for @theFreshnessScanReturnedAnUnexpected.
  ///
  /// In en, this message translates to:
  /// **'The freshness scan returned an unexpected response. Please try again.'**
  String get theFreshnessScanReturnedAnUnexpected;

  /// No description provided for @theFreshnessScanTookTooLong.
  ///
  /// In en, this message translates to:
  /// **'The freshness scan took too long. Please try again.'**
  String get theFreshnessScanTookTooLong;

  /// No description provided for @theFreshnessScannerCouldNotProcess.
  ///
  /// In en, this message translates to:
  /// **'The freshness scanner could not process the image. Please try again.'**
  String get theFreshnessScannerCouldNotProcess;

  /// No description provided for @theGcashAccountNameNumberQr.
  ///
  /// In en, this message translates to:
  /// **'The GCash account name, number, QR code and payment instructions are shown on the payment screen when you request a plan. They are set by BagsakAni and may change, so always use the details shown there.'**
  String get theGcashAccountNameNumberQr;

  /// No description provided for @theIdListCouldNotBe.
  ///
  /// In en, this message translates to:
  /// **'The ID list could not be loaded'**
  String get theIdListCouldNotBe;

  /// No description provided for @theImageDoesNotProvideEnough.
  ///
  /// In en, this message translates to:
  /// **'The image does not provide enough visual information.'**
  String get theImageDoesNotProvideEnough;

  /// No description provided for @theMapCouldNotLoadCompletely.
  ///
  /// In en, this message translates to:
  /// **'The map could not load completely. Check your connection.'**
  String get theMapCouldNotLoadCompletely;

  /// No description provided for @thePhotoIsNotClearEnough.
  ///
  /// In en, this message translates to:
  /// **'The photo is not clear enough. Please take a clearer photo showing the product.'**
  String get thePhotoIsNotClearEnough;

  /// No description provided for @thePhotoIsTooBrightAvoid.
  ///
  /// In en, this message translates to:
  /// **'The photo is too bright. Avoid direct light or flash glare.'**
  String get thePhotoIsTooBrightAvoid;

  /// No description provided for @thePhotoIsTooDarkMove.
  ///
  /// In en, this message translates to:
  /// **'The photo is too dark. Move to a brighter place.'**
  String get thePhotoIsTooDarkMove;

  /// No description provided for @thePhotoIsTooSmallMove.
  ///
  /// In en, this message translates to:
  /// **'The photo is too small. Move closer and take it again.'**
  String get thePhotoIsTooSmallMove;

  /// No description provided for @thePhotoLooksBlankMakeSure.
  ///
  /// In en, this message translates to:
  /// **'The photo looks blank. Make sure nothing covers the camera.'**
  String get thePhotoLooksBlankMakeSure;

  /// No description provided for @thePhotoLooksBlurryHoldThe.
  ///
  /// In en, this message translates to:
  /// **'The photo looks blurry. Hold the phone steady and tap to focus.'**
  String get thePhotoLooksBlurryHoldThe;

  /// No description provided for @thePriceIsAPaymentFor.
  ///
  /// In en, this message translates to:
  /// **'The {name} price is {expected}. A payment for a different amount cannot be approved.'**
  String thePriceIsAPaymentFor(Object? name, Object? expected);

  /// No description provided for @theProductAppearsFreshBasedOn.
  ///
  /// In en, this message translates to:
  /// **'The product appears fresh based on its visible condition.'**
  String get theProductAppearsFreshBasedOn;

  /// No description provided for @theProductLooksModeratelyFreshWith.
  ///
  /// In en, this message translates to:
  /// **'The product looks moderately fresh, with some visible loss of freshness.'**
  String get theProductLooksModeratelyFreshWith;

  /// No description provided for @theRulesForUsingBagsakani.
  ///
  /// In en, this message translates to:
  /// **'The rules for using BagsakAni.'**
  String get theRulesForUsingBagsakani;

  /// No description provided for @theSellerAcceptsYourOrderAnd.
  ///
  /// In en, this message translates to:
  /// **'The seller accepts your order and prepares it.'**
  String get theSellerAcceptsYourOrderAnd;

  /// No description provided for @theSellerBringsItToYour.
  ///
  /// In en, this message translates to:
  /// **'The farmer or a rider brings it to your address.'**
  String get theSellerBringsItToYour;

  /// No description provided for @theSellerCouldNotBeFound.
  ///
  /// In en, this message translates to:
  /// **'The seller could not be found.'**
  String get theSellerCouldNotBeFound;

  /// No description provided for @theSellerIsPreparingYourOrder.
  ///
  /// In en, this message translates to:
  /// **'The seller is preparing your order'**
  String get theSellerIsPreparingYourOrder;

  /// No description provided for @theSellerSentYourOrder.
  ///
  /// In en, this message translates to:
  /// **'The seller sent your order'**
  String get theSellerSentYourOrder;

  /// No description provided for @theSellerWillSeeThatYou.
  ///
  /// In en, this message translates to:
  /// **'The seller will see that you cancelled. This cannot be undone.'**
  String get theSellerWillSeeThatYou;

  /// No description provided for @theServerDidNotConfirmThe.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm the meeting place. Please try again.'**
  String get theServerDidNotConfirmThe;

  /// No description provided for @theServerDidNotConfirmThe2.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm the change. Please try again.'**
  String get theServerDidNotConfirmThe2;

  /// No description provided for @theServerDidNotConfirmThis.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm this change. Please try again.'**
  String get theServerDidNotConfirmThis;

  /// No description provided for @theServerDidNotConfirmYour.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm your order. Please try again.'**
  String get theServerDidNotConfirmYour;

  /// No description provided for @theServerDidNotConfirmYour2.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm your delivery location. Please try again.'**
  String get theServerDidNotConfirmYour2;

  /// No description provided for @theServerDidNotConfirmYour3.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm your pickup point. Please try again.'**
  String get theServerDidNotConfirmYour3;

  /// No description provided for @theServerDidNotConfirmYour4.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm your review. Please try again.'**
  String get theServerDidNotConfirmYour4;

  /// No description provided for @theServerDidNotConfirmYour5.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm your update. Please try again.'**
  String get theServerDidNotConfirmYour5;

  /// No description provided for @theServerDidNotConfirmYour6.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm your store. Please try again.'**
  String get theServerDidNotConfirmYour6;

  /// No description provided for @theServerDidNotConfirmYour7.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm your pickup point. Please try again.'**
  String get theServerDidNotConfirmYour7;

  /// No description provided for @theServerDidNotSaveYour.
  ///
  /// In en, this message translates to:
  /// **'The server did not save your pickup point. Please try again.'**
  String get theServerDidNotSaveYour;

  /// No description provided for @theServerIsNotRespondingRight.
  ///
  /// In en, this message translates to:
  /// **'The server is not responding right now. Please try again shortly.'**
  String get theServerIsNotRespondingRight;

  /// No description provided for @theServerRanIntoAProblem.
  ///
  /// In en, this message translates to:
  /// **'The server ran into a problem. Please try again later.'**
  String get theServerRanIntoAProblem;

  /// No description provided for @theServiceIsUnavailableRightNow.
  ///
  /// In en, this message translates to:
  /// **'The service is unavailable right now. Please try again later.'**
  String get theServiceIsUnavailableRightNow;

  /// No description provided for @theVerificationCodeIsIncorrect.
  ///
  /// In en, this message translates to:
  /// **'The verification code is incorrect.'**
  String get theVerificationCodeIsIncorrect;

  /// No description provided for @theVerificationServiceIsBusyPlease.
  ///
  /// In en, this message translates to:
  /// **'The verification service is busy. Please try again in a few minutes.'**
  String get theVerificationServiceIsBusyPlease;

  /// No description provided for @thesePoliciesAndTheUseOf.
  ///
  /// In en, this message translates to:
  /// **'These policies and the use of BagsakAni are governed by the laws of the {governingLaw}, without prejudice to any rights that users may have under applicable Philippine laws and regulations.'**
  String thesePoliciesAndTheUseOf(Object? governingLaw);

  /// No description provided for @thesePoliciesAreProvidedForInformational.
  ///
  /// In en, this message translates to:
  /// **'These policies are provided for informational purposes and should be reviewed and finalized according to the applicable laws and regulations before production use.'**
  String get thesePoliciesAreProvidedForInformational;

  /// No description provided for @theseRecordsAreKeptOnlyFor.
  ///
  /// In en, this message translates to:
  /// **'These records are kept only for legal, financial, dispute and fraud-prevention purposes. An active subscription ends and is not refunded. Questions: {privacyEmail}.'**
  String theseRecordsAreKeptOnlyFor(Object? privacyEmail);

  /// No description provided for @theseRecordsAreKeptOnlyFor2.
  ///
  /// In en, this message translates to:
  /// **'These records are kept only for legal, financial, security, fraud-prevention and dispute-resolution purposes. Deleting your account does not by itself entitle you to a refund of an active subscription.'**
  String get theseRecordsAreKeptOnlyFor2;

  /// No description provided for @theyRenewWithYourNextPremium.
  ///
  /// In en, this message translates to:
  /// **'{used} They renew with your next Premium term.'**
  String theyRenewWithYourNextPremium(Object? used);

  /// No description provided for @thisAccount.
  ///
  /// In en, this message translates to:
  /// **'this account'**
  String get thisAccount;

  /// No description provided for @thisAccountHasBeenDisabledPlease.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Please contact support.'**
  String get thisAccountHasBeenDisabledPlease;

  /// No description provided for @thisAccountIsNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This account is no longer available.'**
  String get thisAccountIsNoLongerAvailable;

  /// No description provided for @thisAccountIsNoLongerAvailable2.
  ///
  /// In en, this message translates to:
  /// **'This account is no longer available'**
  String get thisAccountIsNoLongerAvailable2;

  /// No description provided for @thisAccountOrEmailIsAlready.
  ///
  /// In en, this message translates to:
  /// **'This account or email is already registered.'**
  String get thisAccountOrEmailIsAlready;

  /// No description provided for @thisCategoryAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This category already exists.'**
  String get thisCategoryAlreadyExists;

  /// No description provided for @thisCodeIsNoLongerValid.
  ///
  /// In en, this message translates to:
  /// **'This code is no longer valid. Please request a new code.'**
  String get thisCodeIsNoLongerValid;

  /// No description provided for @thisCompletesTheOrderAndCannot.
  ///
  /// In en, this message translates to:
  /// **'This completes the order and cannot be undone. Only confirm once you have the items in hand.'**
  String get thisCompletesTheOrderAndCannot;

  /// No description provided for @thisFeatureIsAvailableWithBagsakani.
  ///
  /// In en, this message translates to:
  /// **'This feature is available with BagsakAni Pro.'**
  String get thisFeatureIsAvailableWithBagsakani;

  /// No description provided for @thisFeatureIsNotIncludedIn.
  ///
  /// In en, this message translates to:
  /// **'This feature is not included in your current plan. Upgrade to {requiredValue} to unlock it.'**
  String thisFeatureIsNotIncludedIn(Object? requiredValue);

  /// No description provided for @thisFeatureIsPartOfBagsakani.
  ///
  /// In en, this message translates to:
  /// **'This feature is part of BagsakAni {requiredValue}. Upgrade your plan to use it.'**
  String thisFeatureIsPartOfBagsakani(Object? requiredValue);

  /// No description provided for @thisFieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get thisFieldIsRequired;

  /// No description provided for @thisMobileNumberIsAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'This mobile number is already verified on another BagsakAni account.'**
  String get thisMobileNumberIsAlreadyVerified;

  /// No description provided for @thisOptionIsOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'This option is out of stock.'**
  String get thisOptionIsOutOfStock;

  /// No description provided for @thisOrderHasBeenCancelled.
  ///
  /// In en, this message translates to:
  /// **'This order has been cancelled.'**
  String get thisOrderHasBeenCancelled;

  /// No description provided for @thisOrderHasEndedLocationSharing.
  ///
  /// In en, this message translates to:
  /// **'This order has ended. Location sharing has stopped.'**
  String get thisOrderHasEndedLocationSharing;

  /// No description provided for @thisOrderHasNoSellerTo.
  ///
  /// In en, this message translates to:
  /// **'This order has no seller to review.'**
  String get thisOrderHasNoSellerTo;

  /// No description provided for @thisPasswordIsTooWeakPlease.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak. Please choose a stronger one.'**
  String get thisPasswordIsTooWeakPlease;

  /// No description provided for @thisPhotoCannotBeShownPlease.
  ///
  /// In en, this message translates to:
  /// **'This photo cannot be shown. Please choose another.'**
  String get thisPhotoCannotBeShownPlease;

  /// No description provided for @thisPhotoCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be read. Please take it again.'**
  String get thisPhotoCouldNotBeRead;

  /// No description provided for @thisPhotoCouldNotBeRead2.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be read.'**
  String get thisPhotoCouldNotBeRead2;

  /// No description provided for @thisPlanCannotBePaidFor.
  ///
  /// In en, this message translates to:
  /// **'This plan cannot be paid for right now. Please try again later.'**
  String get thisPlanCannotBePaidFor;

  /// No description provided for @thisProductIsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This product is not available.'**
  String get thisProductIsNotAvailable;

  /// No description provided for @thisProductIsNotForSale.
  ///
  /// In en, this message translates to:
  /// **'This product is not for sale right now.'**
  String get thisProductIsNotForSale;

  /// No description provided for @thisProductWasAssessedAsBased.
  ///
  /// In en, this message translates to:
  /// **'This product was assessed as {label} based on the latest AI freshness scan of its photo.'**
  String thisProductWasAssessedAsBased(Object? label);

  /// No description provided for @thisResetHasExpiredOrWas.
  ///
  /// In en, this message translates to:
  /// **'This reset has expired or was already used. Please request a new code.'**
  String get thisResetHasExpiredOrWas;

  /// No description provided for @thisSeller.
  ///
  /// In en, this message translates to:
  /// **'This seller'**
  String get thisSeller;

  /// No description provided for @thisSeller2.
  ///
  /// In en, this message translates to:
  /// **'this seller'**
  String get thisSeller2;

  /// No description provided for @thisServiceIsCurrentlyUnavailablePlease.
  ///
  /// In en, this message translates to:
  /// **'This service is currently unavailable. Please try again later.'**
  String get thisServiceIsCurrentlyUnavailablePlease;

  /// No description provided for @thisShopHasNothingForSale.
  ///
  /// In en, this message translates to:
  /// **'This shop has nothing for sale right now.'**
  String get thisShopHasNothingForSale;

  /// No description provided for @thisShowsYouCanReceiveTexts.
  ///
  /// In en, this message translates to:
  /// **'{mobileNumberMasked}. This shows you can receive texts on this number; it does not prove who owns the ID.'**
  String thisShowsYouCanReceiveTexts(Object? mobileNumberMasked);

  /// No description provided for @thisSignInMethodIsCurrently.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is currently unavailable. Please try again later.'**
  String get thisSignInMethodIsCurrently;

  /// No description provided for @thisUsesOneOfYourMonthly.
  ///
  /// In en, this message translates to:
  /// **'This uses one of your monthly Feature credits.'**
  String get thisUsesOneOfYourMonthly;

  /// No description provided for @thisUsesOneOfYourMonthly2.
  ///
  /// In en, this message translates to:
  /// **'This uses one of your monthly Promote credits.'**
  String get thisUsesOneOfYourMonthly2;

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// No description provided for @tipAddAPhotoToHelp.
  ///
  /// In en, this message translates to:
  /// **'Tip: Add a photo to help others see your experience!'**
  String get tipAddAPhotoToHelp;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'{r} to {r2}'**
  String to(Object? r, Object? r2);

  /// No description provided for @toChangeYourPasswordOrManage.
  ///
  /// In en, this message translates to:
  /// **'To change your password or manage email verification here, log out and log in again with your email and password.'**
  String get toChangeYourPasswordOrManage;

  /// No description provided for @toContinueSubmitANewRequest.
  ///
  /// In en, this message translates to:
  /// **'To continue, submit a new request for the plan.'**
  String get toContinueSubmitANewRequest;

  /// No description provided for @toCreateAndSecureYourAccount.
  ///
  /// In en, this message translates to:
  /// **'To create and secure your account and keep you signed in.'**
  String get toCreateAndSecureYourAccount;

  /// No description provided for @toKeepTheMarketplaceSafeAnd.
  ///
  /// In en, this message translates to:
  /// **'To keep the marketplace safe and investigate reports of misuse.'**
  String get toKeepTheMarketplaceSafeAnd;

  /// No description provided for @toProcessOrdersAndLetBuyers.
  ///
  /// In en, this message translates to:
  /// **'To process orders and let buyers and sellers arrange delivery, pickup or meet-up.'**
  String get toProcessOrdersAndLetBuyers;

  /// No description provided for @toReviewSellerApplicationsAndSubscription.
  ///
  /// In en, this message translates to:
  /// **'To review seller applications and subscription requests.'**
  String get toReviewSellerApplicationsAndSubscription;

  /// No description provided for @toRunTheAiFreshnessScanner.
  ///
  /// In en, this message translates to:
  /// **'To run the AI Freshness Scanner when a seller requests a scan.'**
  String get toRunTheAiFreshnessScanner;

  /// No description provided for @toSendOrderChatAndAccount.
  ///
  /// In en, this message translates to:
  /// **'To send order, chat and account notifications.'**
  String get toSendOrderChatAndAccount;

  /// No description provided for @toShowProductsStoresAndSellers.
  ///
  /// In en, this message translates to:
  /// **'To show products, stores and sellers, including nearby ones.'**
  String get toShowProductsStoresAndSellers;

  /// No description provided for @toSubscribeToAPaidBuyer.
  ///
  /// In en, this message translates to:
  /// **'To subscribe to a paid buyer plan, pay through GCash and upload the receipt. This creates a Pending request.'**
  String get toSubscribeToAPaidBuyer;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String today(Object? time);

  /// No description provided for @tooManyAttemptsPleaseWaitA.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get tooManyAttemptsPleaseWaitA;

  /// No description provided for @tooManyAttemptsPleaseWaitA2.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get tooManyAttemptsPleaseWaitA2;

  /// No description provided for @tooManyAttemptsPleaseWaitBefore.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait before trying again.'**
  String get tooManyAttemptsPleaseWaitBefore;

  /// No description provided for @tooManyFollowChangesPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'Too many follow changes. Please try again later.'**
  String get tooManyFollowChangesPleaseTry;

  /// No description provided for @tooManyLocationUpdatesPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Too many location updates. Please wait a moment.'**
  String get tooManyLocationUpdatesPleaseWait;

  /// No description provided for @tooManyLoginAttemptsPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'Too many login attempts. Please try again later.'**
  String get tooManyLoginAttemptsPleaseTry;

  /// No description provided for @tooManyRequestsPleaseWaitA.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a while and try again.'**
  String get tooManyRequestsPleaseWaitA;

  /// No description provided for @tooManyRequestsPleaseWaitA2.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a few minutes and try again.'**
  String get tooManyRequestsPleaseWaitA2;

  /// No description provided for @tooManyTriesPleaseWaitA.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait a while and try again.'**
  String get tooManyTriesPleaseWaitA;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @total2.
  ///
  /// In en, this message translates to:
  /// **'Total {total}'**
  String total2(Object? total);

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total Products'**
  String get totalProducts;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total sales'**
  String get totalSales;

  /// No description provided for @totalSales2.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get totalSales2;

  /// No description provided for @townOrCity.
  ///
  /// In en, this message translates to:
  /// **'Town or city'**
  String get townOrCity;

  /// No description provided for @trackMyOrders.
  ///
  /// In en, this message translates to:
  /// **'Track My Orders'**
  String get trackMyOrders;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrder;

  /// No description provided for @tryADifferentNameOrClear.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or clear the search.'**
  String get tryADifferentNameOrClear;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @tryAgain2.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain2;

  /// No description provided for @tryAsking.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get tryAsking;

  /// No description provided for @turnOnIfYouCanDeliver.
  ///
  /// In en, this message translates to:
  /// **'Turn on if you can deliver this product'**
  String get turnOnIfYouCanDeliver;

  /// No description provided for @turnOnLocation.
  ///
  /// In en, this message translates to:
  /// **'Turn On Location'**
  String get turnOnLocation;

  /// No description provided for @turnOnLocationSoWeCan.
  ///
  /// In en, this message translates to:
  /// **'Turn on location so we can show the route to {storeName}.'**
  String turnOnLocationSoWeCan(Object? storeName);

  /// No description provided for @turnOnLocationToSeeStores.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see stores near you.'**
  String get turnOnLocationToSeeStores;

  /// No description provided for @turnsAllAlertsOnOrOff.
  ///
  /// In en, this message translates to:
  /// **'Turns all alerts on or off'**
  String get turnsAllAlertsOnOrOff;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @typeAMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get typeAMessage;

  /// No description provided for @typePasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Type password again'**
  String get typePasswordAgain;

  /// No description provided for @unableToAnalyzeTheProduct.
  ///
  /// In en, this message translates to:
  /// **'Unable to analyze the product'**
  String get unableToAnalyzeTheProduct;

  /// No description provided for @unableToCheckTheCodePlease.
  ///
  /// In en, this message translates to:
  /// **'Unable to check the code. Please check your internet connection.'**
  String get unableToCheckTheCodePlease;

  /// No description provided for @unableToConfidentlyDetermineFreshnessPlease.
  ///
  /// In en, this message translates to:
  /// **'Unable to confidently determine freshness. Please inspect the product manually or scan a clearer photo.'**
  String get unableToConfidentlyDetermineFreshnessPlease;

  /// No description provided for @unableToConnectPleaseCheckYour.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please check your internet connection and tap Verify Code again.'**
  String get unableToConnectPleaseCheckYour;

  /// No description provided for @unableToConnectPleaseCheckYour2.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please check your internet and try again.'**
  String get unableToConnectPleaseCheckYour2;

  /// No description provided for @unableToConnectToTheFreshness.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the freshness scanner. Check your internet connection.'**
  String get unableToConnectToTheFreshness;

  /// No description provided for @unableToGetYourCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Unable to get your current location. Please make sure GPS is enabled and try again.'**
  String get unableToGetYourCurrentLocation;

  /// No description provided for @unableToGetYourCurrentLocation2.
  ///
  /// In en, this message translates to:
  /// **'Unable to get your current location. Please make sure GPS is enabled.'**
  String get unableToGetYourCurrentLocation2;

  /// No description provided for @unableToPlaceYourOrderPlease.
  ///
  /// In en, this message translates to:
  /// **'Unable to place your order. Please try again.'**
  String get unableToPlaceYourOrderPlease;

  /// No description provided for @unableToSendTheCodePlease.
  ///
  /// In en, this message translates to:
  /// **'Unable to send the code. Please check your internet connection.'**
  String get unableToSendTheCodePlease;

  /// No description provided for @unableToSendTheCodePlease2.
  ///
  /// In en, this message translates to:
  /// **'Unable to send the code. Please try again.'**
  String get unableToSendTheCodePlease2;

  /// No description provided for @unableToStartThisChatCheck.
  ///
  /// In en, this message translates to:
  /// **'Unable to start this chat. Check the seller details.'**
  String get unableToStartThisChatCheck;

  /// No description provided for @unableToVerify.
  ///
  /// In en, this message translates to:
  /// **'Unable to Verify'**
  String get unableToVerify;

  /// No description provided for @uncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get uncertain;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @unexpectedResponseFormatWhenCreatingConversation.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response format when creating conversation.'**
  String get unexpectedResponseFormatWhenCreatingConversation;

  /// No description provided for @unexpectedResponseFormatWhenFetchingConversation.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response format when fetching conversation.'**
  String get unexpectedResponseFormatWhenFetchingConversation;

  /// No description provided for @unexpectedResponseFormatWhenSendingImage.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response format when sending image message.'**
  String get unexpectedResponseFormatWhenSendingImage;

  /// No description provided for @unexpectedResponseFormatWhenSendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response format when sending message.'**
  String get unexpectedResponseFormatWhenSendingMessage;

  /// No description provided for @unfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow {who}?'**
  String unfollow(Object? who);

  /// No description provided for @unfollow2.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollow2;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @unitIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Unit is required.'**
  String get unitIsRequired;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @unsafeProductsIncludingSpoiledContaminatedOr.
  ///
  /// In en, this message translates to:
  /// **'Unsafe products, including spoiled, contaminated or recalled food.'**
  String get unsafeProductsIncludingSpoiledContaminatedOr;

  /// No description provided for @untilDate.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String untilDate(Object? date);

  /// No description provided for @upTo100ProductsAnd20.
  ///
  /// In en, this message translates to:
  /// **'Up to 100 products and 20 photos per product.'**
  String get upTo100ProductsAnd20;

  /// No description provided for @upTo10AdditionalStoreLocations.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 additional store locations and a sales report.'**
  String get upTo10AdditionalStoreLocations;

  /// No description provided for @upTo10ProductsAnd3.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 products and 3 photos per product.'**
  String get upTo10ProductsAnd3;

  /// No description provided for @upTo10StoreLocations.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 store locations'**
  String get upTo10StoreLocations;

  /// No description provided for @upTo10StoreLocationsAnd.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 store locations and downloadable sales reports'**
  String get upTo10StoreLocationsAnd;

  /// No description provided for @upTo50ProductsAnd10.
  ///
  /// In en, this message translates to:
  /// **'Up to 50 products and 10 photos per product.'**
  String get upTo50ProductsAnd10;

  /// No description provided for @upTo50ProductsAnd3.
  ///
  /// In en, this message translates to:
  /// **'Up to 50 products and 3 photos per product.'**
  String get upTo50ProductsAnd3;

  /// No description provided for @upToActiveProducts.
  ///
  /// In en, this message translates to:
  /// **'Up to {maximumProducts} active products'**
  String upToActiveProducts(Object? maximumProducts);

  /// No description provided for @upToActiveProductsAndAi.
  ///
  /// In en, this message translates to:
  /// **'Up to {maximumProducts} active products and {aiScans} AI Freshness Scans during the trial.'**
  String upToActiveProductsAndAi(Object? maximumProducts, Object? aiScans);

  /// No description provided for @upcomingSale.
  ///
  /// In en, this message translates to:
  /// **'Upcoming sale: {unit}'**
  String upcomingSale(Object? unit);

  /// No description provided for @updateBagsakPresyoOffer.
  ///
  /// In en, this message translates to:
  /// **'Update Bagsak Presyo Offer'**
  String get updateBagsakPresyoOffer;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @upgradeTo.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to {requiredPlan}'**
  String upgradeTo(Object? requiredPlan);

  /// No description provided for @upgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get upgradeToPro;

  /// No description provided for @uploadBanner.
  ///
  /// In en, this message translates to:
  /// **'Upload banner'**
  String get uploadBanner;

  /// No description provided for @uploadDocumentIdPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Document / ID Photo'**
  String get uploadDocumentIdPhoto;

  /// No description provided for @uploadProductPhotos.
  ///
  /// In en, this message translates to:
  /// **'Upload Product Photos'**
  String get uploadProductPhotos;

  /// No description provided for @uploadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Upload Receipt'**
  String get uploadReceipt;

  /// No description provided for @uploadYourGcashReceipt.
  ///
  /// In en, this message translates to:
  /// **'Upload your GCash receipt.'**
  String get uploadYourGcashReceipt;

  /// No description provided for @uploadYourPaymentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Upload your payment receipt'**
  String get uploadYourPaymentReceipt;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {count, plural, =1{1 photo} other{{count} photos}}…'**
  String uploading(int count);

  /// No description provided for @uploadingYourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading your photo… {progress}%'**
  String uploadingYourPhoto(Object? progress);

  /// No description provided for @useADifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useADifferentEmail;

  /// No description provided for @useADifferentNumber.
  ///
  /// In en, this message translates to:
  /// **'Use a different number'**
  String get useADifferentNumber;

  /// No description provided for @useAsMyMainAddress.
  ///
  /// In en, this message translates to:
  /// **'Use as my main address'**
  String get useAsMyMainAddress;

  /// No description provided for @useChatFor.
  ///
  /// In en, this message translates to:
  /// **'Use chat for'**
  String get useChatFor;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current Location'**
  String get useCurrentLocation;

  /// No description provided for @useGenuinePhotosOfTheActual.
  ///
  /// In en, this message translates to:
  /// **'Use genuine photos of the actual product being sold.'**
  String get useGenuinePhotosOfTheActual;

  /// No description provided for @useGoodLightAvoidGlareAnd.
  ///
  /// In en, this message translates to:
  /// **'Use good light. Avoid glare and shadows.'**
  String get useGoodLightAvoidGlareAnd;

  /// No description provided for @useMyCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyCurrentLocation;

  /// No description provided for @useMyCurrentLocation2.
  ///
  /// In en, this message translates to:
  /// **'Use My Current Location'**
  String get useMyCurrentLocation2;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use My Location'**
  String get useMyLocation;

  /// No description provided for @useTheRealIdNotA.
  ///
  /// In en, this message translates to:
  /// **'Use the real ID, not a photocopy or a screen.'**
  String get useTheRealIdNotA;

  /// No description provided for @useThisLocation.
  ///
  /// In en, this message translates to:
  /// **'Use This Location'**
  String get useThisLocation;

  /// No description provided for @useUnit.
  ///
  /// In en, this message translates to:
  /// **'Use Unit'**
  String get useUnit;

  /// No description provided for @usedToNotifyClosestBuyersFirst.
  ///
  /// In en, this message translates to:
  /// **'Where buyers and riders collect your goods: a market stall, store, barangay hall or your farm gate. Choose a public place; don\'t pin your house.'**
  String get usedToNotifyClosestBuyersFirst;

  /// No description provided for @usingGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'Using GPS Location'**
  String get usingGpsLocation;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until: {expires}'**
  String validUntil(Object? expires);

  /// No description provided for @vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get vegetables;

  /// No description provided for @verificationEmailSentCheckYourInbox.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Check your inbox and spam folder.'**
  String get verificationEmailSentCheckYourInbox;

  /// No description provided for @verificationExpired.
  ///
  /// In en, this message translates to:
  /// **'Verification Expired'**
  String get verificationExpired;

  /// No description provided for @verificationInProgress.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress'**
  String get verificationInProgress;

  /// No description provided for @verificationInProgressTapToContinue.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress — tap to continue'**
  String get verificationInProgressTapToContinue;

  /// No description provided for @verificationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Verification submitted'**
  String get verificationSubmitted;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @verifiedFor24Hours.
  ///
  /// In en, this message translates to:
  /// **'Verified for 24 hours'**
  String get verifiedFor24Hours;

  /// No description provided for @verifiedMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Verified mobile number'**
  String get verifiedMobileNumber;

  /// No description provided for @verifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'Verified seller'**
  String get verifiedSeller;

  /// No description provided for @verifiedSeller2.
  ///
  /// In en, this message translates to:
  /// **'Verified Seller'**
  String get verifiedSeller2;

  /// No description provided for @verifiedUntil.
  ///
  /// In en, this message translates to:
  /// **'Verified until {expiresAt}'**
  String verifiedUntil(Object? expiresAt);

  /// No description provided for @verifyAgain.
  ///
  /// In en, this message translates to:
  /// **'Verify again'**
  String get verifyAgain;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @verifyPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify phone'**
  String get verifyPhone;

  /// No description provided for @verifyThisNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify this number'**
  String get verifyThisNumber;

  /// No description provided for @verifyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyYourEmail;

  /// No description provided for @verifyYourIdentityToEarnThe.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to earn the Verified Seller badge. It takes about 5 minutes.'**
  String get verifyYourIdentityToEarnThe;

  /// No description provided for @verifyYourPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone number'**
  String get verifyYourPhoneNumber;

  /// No description provided for @verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get verifying;

  /// No description provided for @version100.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get version100;

  /// No description provided for @veryPoor.
  ///
  /// In en, this message translates to:
  /// **'Very Poor'**
  String get veryPoor;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// No description provided for @viewLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'View Live Location'**
  String get viewLiveLocation;

  /// No description provided for @viewMeetUpPoint.
  ///
  /// In en, this message translates to:
  /// **'View Meet-Up Point'**
  String get viewMeetUpPoint;

  /// No description provided for @viewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get viewOnMap;

  /// No description provided for @viewOnMap2.
  ///
  /// In en, this message translates to:
  /// **'View on Map'**
  String get viewOnMap2;

  /// No description provided for @viewOrder.
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get viewOrder;

  /// No description provided for @viewPlans.
  ///
  /// In en, this message translates to:
  /// **'View plans'**
  String get viewPlans;

  /// No description provided for @viewPlans2.
  ///
  /// In en, this message translates to:
  /// **'View Plans'**
  String get viewPlans2;

  /// No description provided for @viewProduct.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get viewProduct;

  /// No description provided for @viewShop.
  ///
  /// In en, this message translates to:
  /// **'View shop'**
  String get viewShop;

  /// No description provided for @viewStatus.
  ///
  /// In en, this message translates to:
  /// **'View status'**
  String get viewStatus;

  /// No description provided for @viewStore.
  ///
  /// In en, this message translates to:
  /// **'View Store'**
  String get viewStore;

  /// No description provided for @violationsMayLeadToListingRemoval.
  ///
  /// In en, this message translates to:
  /// **'Violations may lead to listing removal, feature restrictions, or suspension of the seller account.'**
  String get violationsMayLeadToListingRemoval;

  /// No description provided for @visibleSignsOfReducedFreshnessWere.
  ///
  /// In en, this message translates to:
  /// **'Visible signs of reduced freshness were detected.'**
  String get visibleSignsOfReducedFreshnessWere;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;

  /// No description provided for @waitingForAdminReview.
  ///
  /// In en, this message translates to:
  /// **'Waiting for admin review'**
  String get waitingForAdminReview;

  /// No description provided for @waitingForReview.
  ///
  /// In en, this message translates to:
  /// **'Waiting for review'**
  String get waitingForReview;

  /// No description provided for @waitingForTheAnswer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the answer'**
  String get waitingForTheAnswer;

  /// No description provided for @waitingForTheBuyerSPhone.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the buyer\'s phone to send a location…'**
  String get waitingForTheBuyerSPhone;

  /// No description provided for @waitingForTheBuyerToConfirm.
  ///
  /// In en, this message translates to:
  /// **'{transactionMethod}. Waiting for the buyer to confirm they got it.'**
  String waitingForTheBuyerToConfirm(Object? transactionMethod);

  /// No description provided for @waitingForTheHarvest.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the harvest'**
  String get waitingForTheHarvest;

  /// No description provided for @waitingForTheSeller.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the seller'**
  String get waitingForTheSeller;

  /// No description provided for @orderWaitingForYourPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your payment'**
  String get orderWaitingForYourPayment;

  /// No description provided for @waitingForVerification.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Verification'**
  String get waitingForVerification;

  /// No description provided for @warehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouse;

  /// No description provided for @weAreMatchingYourFaceTo.
  ///
  /// In en, this message translates to:
  /// **'We are matching your face to your ID and checking that the photo is live.'**
  String get weAreMatchingYourFaceTo;

  /// No description provided for @weAreReadingYourIdAnd.
  ///
  /// In en, this message translates to:
  /// **'We are reading your ID and checking that it is genuine.'**
  String get weAreReadingYourIdAnd;

  /// No description provided for @weCannotSendMoreCodesRight.
  ///
  /// In en, this message translates to:
  /// **'We cannot send more codes right now. Please try again later.'**
  String get weCannotSendMoreCodesRight;

  /// No description provided for @weCouldNotCheckThisDevice.
  ///
  /// In en, this message translates to:
  /// **'We could not check this device for phone verification. Please try again later.'**
  String get weCouldNotCheckThisDevice;

  /// No description provided for @weCouldNotGetYourLocation.
  ///
  /// In en, this message translates to:
  /// **'We could not get your location right now. {why}'**
  String weCouldNotGetYourLocation(Object? why);

  /// No description provided for @weCouldNotLoadReviewsRight.
  ///
  /// In en, this message translates to:
  /// **'We could not load reviews right now.'**
  String get weCouldNotLoadReviewsRight;

  /// No description provided for @weCouldNotSendTheEmail.
  ///
  /// In en, this message translates to:
  /// **'We could not send the email just now. Tap \"Resend email\" to get a verification link at'**
  String get weCouldNotSendTheEmail;

  /// No description provided for @weCouldNotSendTheVerification.
  ///
  /// In en, this message translates to:
  /// **'We could not send the verification code right now. Please try again in a few minutes.'**
  String get weCouldNotSendTheVerification;

  /// No description provided for @weCouldNotVerifyYourPhone.
  ///
  /// In en, this message translates to:
  /// **'We could not verify your phone number. Please try again.'**
  String get weCouldNotVerifyYourPhone;

  /// No description provided for @weCouldnTConfidentlyAssessThis.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confidently assess this product. Try taking a clearer photo.'**
  String get weCouldnTConfidentlyAssessThis;

  /// No description provided for @weMayUpdateTheseTermsThe.
  ///
  /// In en, this message translates to:
  /// **'We may update these Terms. The \"Last updated\" date at the top of this page shows the latest version. Continuing to use BagsakAni after a change means you accept the updated Terms.'**
  String get weMayUpdateTheseTermsThe;

  /// No description provided for @weReceivedYourPaymentReceiptAn.
  ///
  /// In en, this message translates to:
  /// **'We received your payment receipt. An admin will review it shortly.'**
  String get weReceivedYourPaymentReceiptAn;

  /// No description provided for @weRetainAccountAndPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'We retain account and personal information for as long as necessary to provide the service and maintain your account. After account deletion, personal information will generally be deleted or anonymized within 30 days, unless retention is required for legal, financial, security, fraud-prevention, dispute-resolution, or legitimate business-record purposes.'**
  String get weRetainAccountAndPersonalInformation;

  /// No description provided for @weSentA6DigitVerification.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit verification code to'**
  String get weSentA6DigitVerification;

  /// No description provided for @weSentANewCodeTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a new code to {maskedNumber}.'**
  String weSentANewCodeTo(Object? maskedNumber);

  /// No description provided for @weSentANewVerificationLink.
  ///
  /// In en, this message translates to:
  /// **'We sent a new verification link to'**
  String get weSentANewVerificationLink;

  /// No description provided for @weSentAVerificationLinkTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to'**
  String get weSentAVerificationLinkTo;

  /// No description provided for @weUseLocationTo.
  ///
  /// In en, this message translates to:
  /// **'We use location to'**
  String get weUseLocationTo;

  /// No description provided for @weWillNotifyYouWhenIt.
  ///
  /// In en, this message translates to:
  /// **'We will notify you when it is reviewed.'**
  String get weWillNotifyYouWhenIt;

  /// No description provided for @weWillTextA6Digit.
  ///
  /// In en, this message translates to:
  /// **'We will text a 6-digit code to your mobile number.'**
  String get weWillTextA6Digit;

  /// No description provided for @weak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get weak;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @whatAnAiFreshnessResultDoes.
  ///
  /// In en, this message translates to:
  /// **'What an AI freshness result does and does not mean.'**
  String get whatAnAiFreshnessResultDoes;

  /// No description provided for @whatAreMyBestSellingProducts.
  ///
  /// In en, this message translates to:
  /// **'What are my best-selling products this month?'**
  String get whatAreMyBestSellingProducts;

  /// No description provided for @whatAreTheCheapestTomatoesRight.
  ///
  /// In en, this message translates to:
  /// **'What are the cheapest tomatoes right now?'**
  String get whatAreTheCheapestTomatoesRight;

  /// No description provided for @whatAreTheCurrentPricesOf.
  ///
  /// In en, this message translates to:
  /// **'What are the current prices of vegetables and fruits?'**
  String get whatAreTheCurrentPricesOf;

  /// No description provided for @whatFreshProductsAreAvailableToday.
  ///
  /// In en, this message translates to:
  /// **'What fresh products are available today?'**
  String get whatFreshProductsAreAvailableToday;

  /// No description provided for @whatHappensNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get whatHappensNext;

  /// No description provided for @whatIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'What is deleted'**
  String get whatIsDeleted;

  /// No description provided for @whatIsKept.
  ///
  /// In en, this message translates to:
  /// **'What is kept'**
  String get whatIsKept;

  /// No description provided for @whatMayAndMayNotBe.
  ///
  /// In en, this message translates to:
  /// **'What may and may not be sold.'**
  String get whatMayAndMayNotBe;

  /// No description provided for @whatThisConfirms.
  ///
  /// In en, this message translates to:
  /// **'What this confirms'**
  String get whatThisConfirms;

  /// No description provided for @whatWeCollectWhyAndHow.
  ///
  /// In en, this message translates to:
  /// **'What we collect, why, and how it is protected.'**
  String get whatWeCollectWhyAndHow;

  /// No description provided for @whatWeExpectFromEverySeller.
  ///
  /// In en, this message translates to:
  /// **'What we expect from every seller.'**
  String get whatWeExpectFromEverySeller;

  /// No description provided for @whatWeKeep.
  ///
  /// In en, this message translates to:
  /// **'What we keep'**
  String get whatWeKeep;

  /// No description provided for @whatWereTheMostSoldVegetables.
  ///
  /// In en, this message translates to:
  /// **'What were the most sold vegetables last month?'**
  String get whatWereTheMostSoldVegetables;

  /// No description provided for @whatWillBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'What will be deleted'**
  String get whatWillBeDeleted;

  /// No description provided for @whenAndWhyBagsakaniUsesLocation.
  ///
  /// In en, this message translates to:
  /// **'When and why BagsakAni uses location.'**
  String get whenAndWhyBagsakaniUsesLocation;

  /// No description provided for @whenDidYouPay.
  ///
  /// In en, this message translates to:
  /// **'When did you pay?'**
  String get whenDidYouPay;

  /// No description provided for @whenPeopleFollowThisAccountThey.
  ///
  /// In en, this message translates to:
  /// **'When people follow this account, they\'ll appear here.'**
  String get whenPeopleFollowThisAccountThey;

  /// No description provided for @whenYourOrderChanges.
  ///
  /// In en, this message translates to:
  /// **'When your order changes'**
  String get whenYourOrderChanges;

  /// No description provided for @whereAndWhenToMeet.
  ///
  /// In en, this message translates to:
  /// **'Where and when to meet'**
  String get whereAndWhenToMeet;

  /// No description provided for @whereAreMyOrders.
  ///
  /// In en, this message translates to:
  /// **'Where are my orders?'**
  String get whereAreMyOrders;

  /// No description provided for @whereIsMyOrder.
  ///
  /// In en, this message translates to:
  /// **'Where is my order?'**
  String get whereIsMyOrder;

  /// No description provided for @whichFarmersAndSellersAreNear.
  ///
  /// In en, this message translates to:
  /// **'Which farmers and sellers are near me?'**
  String get whichFarmersAndSellersAreNear;

  /// No description provided for @whichIdWillYouUse.
  ///
  /// In en, this message translates to:
  /// **'Which ID will you use?'**
  String get whichIdWillYouUse;

  /// No description provided for @whichOfMyProductsAreSelling.
  ///
  /// In en, this message translates to:
  /// **'Which of my products are selling slowly?'**
  String get whichOfMyProductsAreSelling;

  /// No description provided for @whichOrdersDoINeedTo.
  ///
  /// In en, this message translates to:
  /// **'Which orders do I need to ship?'**
  String get whichOrdersDoINeedTo;

  /// No description provided for @whileARequestIsPendingYour.
  ///
  /// In en, this message translates to:
  /// **'While a request is pending, your current plan stays unchanged.'**
  String get whileARequestIsPendingYour;

  /// No description provided for @whoSellsMangoesNearMe.
  ///
  /// In en, this message translates to:
  /// **'Who sells mangoes near me?'**
  String get whoSellsMangoesNearMe;

  /// No description provided for @whoWeShareItWith.
  ///
  /// In en, this message translates to:
  /// **'Who we share it with'**
  String get whoWeShareItWith;

  /// No description provided for @whySellOnBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Why Sell on BagsakAni?'**
  String get whySellOnBagsakani;

  /// No description provided for @wildlifeEndangeredSpeciesOrProductsMade.
  ///
  /// In en, this message translates to:
  /// **'Wildlife, endangered species, or products made from protected wildlife.'**
  String get wildlifeEndangeredSpeciesOrProductsMade;

  /// No description provided for @withdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get withdrawn;

  /// No description provided for @within12BusinessDays.
  ///
  /// In en, this message translates to:
  /// **'Within 1–2 business days'**
  String get within12BusinessDays;

  /// No description provided for @writeAReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeAReview;

  /// No description provided for @yesIReceivedIt.
  ///
  /// In en, this message translates to:
  /// **'Yes, I received it'**
  String get yesIReceivedIt;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @youAreAVerifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'You are a Verified Seller'**
  String get youAreAVerifiedSeller;

  /// No description provided for @youAreNotAllowedToPlace.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to place this order.'**
  String get youAreNotAllowedToPlace;

  /// No description provided for @youAreNotAuthorizedToStart.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized to start this conversation.'**
  String get youAreNotAuthorizedToStart;

  /// No description provided for @youAreNotSignedInPlease.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in. Please log in again.'**
  String get youAreNotSignedInPlease;

  /// No description provided for @youAreNowOnTheFree.
  ///
  /// In en, this message translates to:
  /// **'You are now on the Free plan.'**
  String get youAreNowOnTheFree;

  /// No description provided for @youAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get youAreOffline;

  /// No description provided for @youAreOnTheFreePlan.
  ///
  /// In en, this message translates to:
  /// **'You are on the free plan. You can subscribe again anytime.'**
  String get youAreOnTheFreePlan;

  /// No description provided for @youCanAddUpToStore.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {limit} store locations on your plan.'**
  String youCanAddUpToStore(Object? limit);

  /// No description provided for @youCanAlsoFindAnswersIn.
  ///
  /// In en, this message translates to:
  /// **'You can also find answers in Help from your Profile.'**
  String get youCanAlsoFindAnswersIn;

  /// No description provided for @youCanAttachUpToPhotos.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to {kMaxReviewPhotos} photos.'**
  String youCanAttachUpToPhotos(Object? kMaxReviewPhotos);

  /// No description provided for @youCanDenyOrTurnOff.
  ///
  /// In en, this message translates to:
  /// **'You can deny or turn off location permission in your phone settings. You can still browse and type an address manually.'**
  String get youCanDenyOrTurnOff;

  /// No description provided for @youCanStillBrowseTheMap.
  ///
  /// In en, this message translates to:
  /// **'You can still browse the map.'**
  String get youCanStillBrowseTheMap;

  /// No description provided for @youCanSubmitANewRequest.
  ///
  /// In en, this message translates to:
  /// **'You can submit a new request below.'**
  String get youCanSubmitANewRequest;

  /// No description provided for @youCanTCreateAnAccount.
  ///
  /// In en, this message translates to:
  /// **'You can\'t create an account'**
  String get youCanTCreateAnAccount;

  /// No description provided for @youDoNotHavePermissionTo.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do that.'**
  String get youDoNotHavePermissionTo;

  /// No description provided for @youDonTHaveAStore.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a store location yet.'**
  String get youDonTHaveAStore;

  /// No description provided for @youHaveAskedForSeveralCodes.
  ///
  /// In en, this message translates to:
  /// **'You have asked for several codes. Please wait a while and try again later.'**
  String get youHaveAskedForSeveralCodes;

  /// No description provided for @youHaveAskedForSeveralCodes2.
  ///
  /// In en, this message translates to:
  /// **'You have asked for several codes. If none arrived, please try again later.'**
  String get youHaveAskedForSeveralCodes2;

  /// No description provided for @youHaveReachedTheMaximumNumber.
  ///
  /// In en, this message translates to:
  /// **'You have reached the maximum number of store locations.'**
  String get youHaveReachedTheMaximumNumber;

  /// No description provided for @youHaveReachedYourPhotoLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached your photo limit for this product.'**
  String get youHaveReachedYourPhotoLimit;

  /// No description provided for @youHaveReachedYourPhotoLimit2.
  ///
  /// In en, this message translates to:
  /// **'You have reached your {maxImages}-photo limit for this product.'**
  String youHaveReachedYourPhotoLimit2(Object? maxImages);

  /// No description provided for @youHaveReachedYourPhotoLimit3.
  ///
  /// In en, this message translates to:
  /// **'You have reached your {maxImages}-photo limit. Upgrade your plan to add more.'**
  String youHaveReachedYourPhotoLimit3(Object? maxImages);

  /// No description provided for @youHaveReachedYourPlanLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached your plan limit of {limit} active products. Archive a product or upgrade to add more.'**
  String youHaveReachedYourPlanLimit(Object? limit);

  /// No description provided for @youHaveReachedYourPlanS.
  ///
  /// In en, this message translates to:
  /// **'You have reached your plan\'s product limit. Archive a product or upgrade to add more.'**
  String get youHaveReachedYourPlanS;

  /// No description provided for @youHaveUsedAllAiFreshness.
  ///
  /// In en, this message translates to:
  /// **'You have used all {aiScanLimit} AI Freshness Scans included in your {name} plan {aiScanPeriodLabel}.'**
  String youHaveUsedAllAiFreshness(
    Object? aiScanLimit,
    Object? name,
    Object? aiScanPeriodLabel,
  );

  /// No description provided for @youHaveUsedAllFeaturedPlacements.
  ///
  /// In en, this message translates to:
  /// **'You have used all featured placements for this period.'**
  String get youHaveUsedAllFeaturedPlacements;

  /// No description provided for @youHaveUsedAllProductPromotions.
  ///
  /// In en, this message translates to:
  /// **'You have used all product promotions for this period.'**
  String get youHaveUsedAllProductPromotions;

  /// No description provided for @youMayHaveRightsUnderThe.
  ///
  /// In en, this message translates to:
  /// **'You may have rights under the Philippine Data Privacy Act of 2012 (Republic Act No. 10173), including the right to be informed, to access, to correct, to object and to request deletion of your personal data. You can update your name, phone, photo and addresses in the app at any time, and delete your account in the app under Settings → Account & data → Delete account. See \"Account & Data Rights\" for deletion requests.'**
  String get youMayHaveRightsUnderThe;

  /// No description provided for @youMustBeAtLeastYears.
  ///
  /// In en, this message translates to:
  /// **'You must be at least {minimumAge} years old to create and use a BagsakAni account.'**
  String youMustBeAtLeastYears(Object? minimumAge);

  /// No description provided for @youMustGiveAccurateInformationAnd.
  ///
  /// In en, this message translates to:
  /// **'You must give accurate information and verify your email address.'**
  String get youMustGiveAccurateInformationAnd;

  /// No description provided for @youMustHaveAVerifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'You must have a verified seller account to switch to Seller Mode.'**
  String get youMustHaveAVerifiedSeller;

  /// No description provided for @youPayTheSellerInCash.
  ///
  /// In en, this message translates to:
  /// **'You pay the seller in cash when you receive the order by delivery, store pickup or meet-up.'**
  String get youPayTheSellerInCash;

  /// No description provided for @youReSendingMessagesQuicklyPlease.
  ///
  /// In en, this message translates to:
  /// **'You\'re sending messages quickly. Please wait a moment and try again.'**
  String get youReSendingMessagesQuicklyPlease;

  /// No description provided for @youReceivedYourOrder.
  ///
  /// In en, this message translates to:
  /// **'You received your order'**
  String get youReceivedYourOrder;

  /// No description provided for @youSave.
  ///
  /// In en, this message translates to:
  /// **'You save {savings}'**
  String youSave(Object? savings);

  /// No description provided for @youStayOnYourCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'You stay on your current plan until it is approved.'**
  String get youStayOnYourCurrentPlan;

  /// No description provided for @youVeReachedTheActiveProduct.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the {productLimit}-active-product limit of the {name} plan. Archive a product or upgrade to add more.'**
  String youVeReachedTheActiveProduct(Object? productLimit, Object? name);

  /// No description provided for @youWillStopGettingUpdatesFrom.
  ///
  /// In en, this message translates to:
  /// **'You will stop getting updates from them. You can follow again anytime.'**
  String get youWillStopGettingUpdatesFrom;

  /// No description provided for @your14DayTrialEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Your 14-day trial ends on {ends}.'**
  String your14DayTrialEndsOn(Object? ends);

  /// No description provided for @your14DayTrialHasEnded.
  ///
  /// In en, this message translates to:
  /// **'Your 14-day trial has ended. Your store is on the Free plan; your products and data are kept.'**
  String get your14DayTrialHasEnded;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @yourAccountCannotBeDeletedRight.
  ///
  /// In en, this message translates to:
  /// **'Your account cannot be deleted right now.'**
  String get yourAccountCannotBeDeletedRight;

  /// No description provided for @yourAccountHasBeenDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get yourAccountHasBeenDeleted;

  /// No description provided for @yourAccountWasCreatedButNot.
  ///
  /// In en, this message translates to:
  /// **'Your account was created, but not as the account type you chose. Please contact support before continuing.'**
  String get yourAccountWasCreatedButNot;

  /// No description provided for @yourAccountWillBeDeletedPermanently.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted permanently. This cannot be undone.'**
  String get yourAccountWillBeDeletedPermanently;

  /// No description provided for @yourBagsakaniAssistant.
  ///
  /// In en, this message translates to:
  /// **'Your BagsakAni Assistant'**
  String get yourBagsakaniAssistant;

  /// No description provided for @yourBannerIsSavedButBuyers.
  ///
  /// In en, this message translates to:
  /// **'Your banner is saved, but buyers only see it while you are on the Pro or Premium plan.'**
  String get yourBannerIsSavedButBuyers;

  /// No description provided for @yourBarangay.
  ///
  /// In en, this message translates to:
  /// **'Your barangay'**
  String get yourBarangay;

  /// No description provided for @yourCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get yourCartIsEmpty;

  /// No description provided for @yourControl.
  ///
  /// In en, this message translates to:
  /// **'Your control'**
  String get yourControl;

  /// No description provided for @yourCoverPhotoChangedAfterThis.
  ///
  /// In en, this message translates to:
  /// **'Your cover photo changed after this scan. Scan again to check the new cover photo.'**
  String get yourCoverPhotoChangedAfterThis;

  /// No description provided for @yourCurrentLocationIsUnavailableRight.
  ///
  /// In en, this message translates to:
  /// **'Your current location is unavailable right now. Please select your location manually on the map.'**
  String get yourCurrentLocationIsUnavailableRight;

  /// No description provided for @yourCurrentLocationIsUnavailableRight2.
  ///
  /// In en, this message translates to:
  /// **'Your current location is unavailable right now. Please try again.'**
  String get yourCurrentLocationIsUnavailableRight2;

  /// No description provided for @yourDeviceLocationIsSwitchedOff.
  ///
  /// In en, this message translates to:
  /// **'Your device location is switched off. {why}'**
  String yourDeviceLocationIsSwitchedOff(Object? why);

  /// No description provided for @yourEmailIsNotVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet. Open the link in the email we sent, then tap \"I\'ve verified my email\".'**
  String get yourEmailIsNotVerifiedYet;

  /// No description provided for @yourEmailIsNotVerifiedYet2.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet.'**
  String get yourEmailIsNotVerifiedYet2;

  /// No description provided for @yourEmailIsVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is verified.'**
  String get yourEmailIsVerified;

  /// No description provided for @yourFirstHarvestIsListed.
  ///
  /// In en, this message translates to:
  /// **'Your first harvest is listed'**
  String get yourFirstHarvestIsListed;

  /// No description provided for @yourGpsSignalIsWeakMove.
  ///
  /// In en, this message translates to:
  /// **'Your GPS signal is weak. Move to an open area for a better location.'**
  String get yourGpsSignalIsWeakMove;

  /// No description provided for @yourHasExpiredSubscribeAgainTo.
  ///
  /// In en, this message translates to:
  /// **'Your {name} has expired. Subscribe again to restore it.'**
  String yourHasExpiredSubscribeAgainTo(Object? name);

  /// No description provided for @yourIdPhotoAndSelfieFor.
  ///
  /// In en, this message translates to:
  /// **'Your ID photo and selfie for this attempt will be cleared and you will begin again from the ID step.'**
  String get yourIdPhotoAndSelfieFor;

  /// No description provided for @yourInformationIsStoredOnBagsakani.
  ///
  /// In en, this message translates to:
  /// **'Your information is stored on BagsakAni\'s servers and database. Access to your data requires your signed-in account, seller verification documents are kept in private storage, and passwords are hashed. No online service can promise perfect security, so please also protect your password and device.'**
  String get yourInformationIsStoredOnBagsakani;

  /// No description provided for @yourLocationIsNoLongerBeing.
  ///
  /// In en, this message translates to:
  /// **'{message} Your location is no longer being sent.'**
  String yourLocationIsNoLongerBeing(Object? message);

  /// No description provided for @yourMeetUpPointWasSent.
  ///
  /// In en, this message translates to:
  /// **'Your meet-up point was sent to the seller.'**
  String get yourMeetUpPointWasSent;

  /// No description provided for @yourMessagesWithInThisConversation.
  ///
  /// In en, this message translates to:
  /// **'Your messages with {name} in this conversation will be deleted.'**
  String yourMessagesWithInThisConversation(Object? name);

  /// No description provided for @yourNameEmailAddressPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Your name, email address, phone number, date of birth and profile photo.'**
  String get yourNameEmailAddressPhoneNumber;

  /// No description provided for @yourOrderIsBeingPrepared.
  ///
  /// In en, this message translates to:
  /// **'Your order is being prepared'**
  String get yourOrderIsBeingPrepared;

  /// No description provided for @yourOrderIsOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Your order is on the way'**
  String get yourOrderIsOnTheWay;

  /// No description provided for @yourOrderIsReady.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready'**
  String get yourOrderIsReady;

  /// No description provided for @yourOrderIsReadyForPickup.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready for pickup'**
  String get yourOrderIsReadyForPickup;

  /// No description provided for @yourOrderIsReadyToHand.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready to hand over where you agreed to meet'**
  String get yourOrderIsReadyToHand;

  /// No description provided for @yourOrderIsReadyToMeet.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready to meet'**
  String get yourOrderIsReadyToMeet;

  /// No description provided for @yourOrderIsReadyToPick.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready to pick up'**
  String get yourOrderIsReadyToPick;

  /// No description provided for @yourOrderMustContainAtLeast.
  ///
  /// In en, this message translates to:
  /// **'Your order must contain at least one item.'**
  String get yourOrderMustContainAtLeast;

  /// No description provided for @yourOrderWasPlaced.
  ///
  /// In en, this message translates to:
  /// **'Your order was placed'**
  String get yourOrderWasPlaced;

  /// No description provided for @yourOwnBagsakaniAccountData.
  ///
  /// In en, this message translates to:
  /// **'Your own BagsakAni account data'**
  String get yourOwnBagsakaniAccountData;

  /// No description provided for @yourPasswordAndSignInSo.
  ///
  /// In en, this message translates to:
  /// **'Your password and sign-in, so you can no longer log in.'**
  String get yourPasswordAndSignInSo;

  /// No description provided for @yourPasswordHasBeenChangedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed successfully.'**
  String get yourPasswordHasBeenChangedSuccessfully;

  /// No description provided for @yourPaymentIsWaitingForAdmin.
  ///
  /// In en, this message translates to:
  /// **'Your payment is waiting for admin verification.'**
  String get yourPaymentIsWaitingForAdmin;

  /// No description provided for @yourPaymentIsWaitingForAdmin2.
  ///
  /// In en, this message translates to:
  /// **'Your {name} payment is waiting for admin verification.'**
  String yourPaymentIsWaitingForAdmin2(Object? name);

  /// No description provided for @yourPhoneNumberIsVerified.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is verified'**
  String get yourPhoneNumberIsVerified;

  /// No description provided for @yourPhoneNumberIsVerified2.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is verified.'**
  String get yourPhoneNumberIsVerified2;

  /// No description provided for @yourPhoneNumberIsVerifiedWe.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is verified. We are saving it to your BagsakAni account.'**
  String get yourPhoneNumberIsVerifiedWe;

  /// No description provided for @yourPhoneSCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s current location'**
  String get yourPhoneSCurrentLocation;

  /// No description provided for @yourPhoneThatCanReceiveText.
  ///
  /// In en, this message translates to:
  /// **'• Your phone that can receive text messages\n• A valid Philippine government ID (not expired)\n• A bright place to take photos'**
  String get yourPhoneThatCanReceiveText;

  /// No description provided for @yourPhotosAreSentSecurelyTo.
  ///
  /// In en, this message translates to:
  /// **'Your photos are sent securely to BagsakAni and checked by our ID verification partner. BagsakAni deletes your ID photo once your selfie has been compared and does not keep your selfie. We keep only the results.'**
  String get yourPhotosAreSentSecurelyTo;

  /// No description provided for @yourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get yourPlan;

  /// No description provided for @yourPlanActivatesOnceItIs.
  ///
  /// In en, this message translates to:
  /// **'Your plan activates once it is approved.'**
  String get yourPlanActivatesOnceItIs;

  /// No description provided for @yourPlanBecomesActiveOnlyAfter.
  ///
  /// In en, this message translates to:
  /// **'Your plan becomes active only after an admin verifies your payment.'**
  String get yourPlanBecomesActiveOnlyAfter;

  /// No description provided for @yourPlanHasExpiredYourProducts.
  ///
  /// In en, this message translates to:
  /// **'Your {planName} plan has expired. Your products and data are kept — subscribe again to restore its benefits.'**
  String yourPlanHasExpiredYourProducts(Object? planName);

  /// No description provided for @yourPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your privacy'**
  String get yourPrivacy;

  /// No description provided for @yourQuestionsToWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your questions to {name} will appear here.'**
  String yourQuestionsToWillAppearHere(Object? name);

  /// No description provided for @yourRequestIsWaitingForAdmin.
  ///
  /// In en, this message translates to:
  /// **'Your {planName} request is waiting for admin approval.'**
  String yourRequestIsWaitingForAdmin(Object? planName);

  /// No description provided for @yourRequestWillBeWithdrawnAnd.
  ///
  /// In en, this message translates to:
  /// **'Your {planName} request will be withdrawn and will not be reviewed. If you already paid, contact support before cancelling.'**
  String yourRequestWillBeWithdrawnAnd(Object? planName);

  /// No description provided for @yourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get yourReview;

  /// No description provided for @yourReviewOptional.
  ///
  /// In en, this message translates to:
  /// **'Your review (optional)'**
  String get yourReviewOptional;

  /// No description provided for @yourRights.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get yourRights;

  /// No description provided for @yourSales.
  ///
  /// In en, this message translates to:
  /// **'Your sales'**
  String get yourSales;

  /// No description provided for @yourSellerApplicationIsPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Your seller application is pending verification by an administrator. Please wait for approval before switching to Seller Mode.'**
  String get yourSellerApplicationIsPendingVerification;

  /// No description provided for @yourSellerCanSeeYourCurrent.
  ///
  /// In en, this message translates to:
  /// **'Your seller can see your current location while you are traveling to the meet-up. Keep BagsakAni open while you travel.'**
  String get yourSellerCanSeeYourCurrent;

  /// No description provided for @yourSellerCannotSeeYourLive.
  ///
  /// In en, this message translates to:
  /// **'Your seller cannot see your live location.'**
  String get yourSellerCannotSeeYourLive;

  /// No description provided for @yourSellerSeesWhereYouAre.
  ///
  /// In en, this message translates to:
  /// **'Your seller sees where you are until you stop sharing or the order ends.'**
  String get yourSellerSeesWhereYouAre;

  /// No description provided for @yourSessionExpiredPleaseLogIn.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again to place this order.'**
  String get yourSessionExpiredPleaseLogIn;

  /// No description provided for @yourSessionExpiredPleaseLogIn2.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again to see stores.'**
  String get yourSessionExpiredPleaseLogIn2;

  /// No description provided for @yourSessionExpiredPleaseLogIn3.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again to manage your store.'**
  String get yourSessionExpiredPleaseLogIn3;

  /// No description provided for @yourSessionExpiredPleaseLogIn4.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again to manage your pickup point.'**
  String get yourSessionExpiredPleaseLogIn4;

  /// No description provided for @yourSessionHasExpiredPleaseLog.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get yourSessionHasExpiredPleaseLog;

  /// No description provided for @yourSessionHasExpiredPleaseLog2.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again to post your review.'**
  String get yourSessionHasExpiredPleaseLog2;

  /// No description provided for @yourSessionHasExpiredPleaseLog3.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log out and log in again.'**
  String get yourSessionHasExpiredPleaseLog3;

  /// No description provided for @yourShop.
  ///
  /// In en, this message translates to:
  /// **'Your shop'**
  String get yourShop;

  /// No description provided for @yourShopIsNotOnThe.
  ///
  /// In en, this message translates to:
  /// **'Your pickup point is not on the map yet. Set it so buyers can find you.'**
  String get yourShopIsNotOnThe;

  /// No description provided for @yourShopLocationIsSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Buyers and riders see your pickup point on the BagsakAni Map. Where buyers and riders collect your goods: a market stall, store, barangay hall or your farm gate. Choose a public place; don\'t pin your house.'**
  String get yourShopLocationIsSavedTo;

  /// No description provided for @yourShopLocationWasNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your pickup point was not saved. {message}'**
  String yourShopLocationWasNotSaved(Object? message);

  /// No description provided for @yourSignInEmailItCannot.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in email. It cannot be changed here.'**
  String get yourSignInEmailItCannot;

  /// No description provided for @yourStore.
  ///
  /// In en, this message translates to:
  /// **'Your store'**
  String get yourStore;

  /// No description provided for @yourStoreHasBeenRemovedFrom.
  ///
  /// In en, this message translates to:
  /// **'Your store has been removed from the map.'**
  String get yourStoreHasBeenRemovedFrom;

  /// No description provided for @yourStoreHasBeenSavedBuyers.
  ///
  /// In en, this message translates to:
  /// **'Your store has been saved. Buyers can now find you on the map.'**
  String get yourStoreHasBeenSavedBuyers;

  /// No description provided for @yourStoreIsOnTheFree.
  ///
  /// In en, this message translates to:
  /// **'Your store is on the Free plan.'**
  String get yourStoreIsOnTheFree;

  /// No description provided for @yourStoreIsVisibleToBuyers.
  ///
  /// In en, this message translates to:
  /// **'Your store is visible to buyers on the BagsakAni Map. Buyers can tap your pin to see your store, get directions, and shop your products.'**
  String get yourStoreIsVisibleToBuyers;

  /// No description provided for @yourStoreOnBuyersNearbyStores.
  ///
  /// In en, this message translates to:
  /// **'Your store on buyers\' Nearby Stores map'**
  String get yourStoreOnBuyersNearbyStores;

  /// No description provided for @yourStoreWillBeHiddenFrom.
  ///
  /// In en, this message translates to:
  /// **'Your store will be hidden from the buyers\' Nearby Stores map. Your store details are kept, and you can place your pin again anytime to go live.'**
  String get yourStoreWillBeHiddenFrom;

  /// No description provided for @yourStoreWillSwitchToThe.
  ///
  /// In en, this message translates to:
  /// **'Your store will switch to the Free plan with a 10-active-product limit. Nothing is deleted; extra listings are hidden until you upgrade.'**
  String get yourStoreWillSwitchToThe;

  /// No description provided for @yourSubscriptionBecomesActiveOnlyAfter.
  ///
  /// In en, this message translates to:
  /// **'Your subscription becomes active only after an admin verifies your payment.'**
  String get yourSubscriptionBecomesActiveOnlyAfter;

  /// No description provided for @yourSubscriptionHasExpiredRenewIt.
  ///
  /// In en, this message translates to:
  /// **'Your subscription has expired. Renew it to use this feature again.'**
  String get yourSubscriptionHasExpiredRenewIt;

  /// No description provided for @yourSubscriptionIsAwaitingAdminApproval.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is awaiting admin approval. AI Freshness Check unlocks once it is approved.'**
  String get yourSubscriptionIsAwaitingAdminApproval;

  /// No description provided for @yourSubscriptionIsAwaitingAdminApproval2.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is awaiting admin approval. You can use this feature once it is approved.'**
  String get yourSubscriptionIsAwaitingAdminApproval2;

  /// No description provided for @yourSubscriptionIsAwaitingAdminApproval3.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is awaiting admin approval. Freshness Scan unlocks once your plan is approved.'**
  String get yourSubscriptionIsAwaitingAdminApproval3;

  /// No description provided for @yourSubscriptionRequestWasNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Your {planName} subscription request was not approved.'**
  String yourSubscriptionRequestWasNotApproved(Object? planName);

  /// No description provided for @yourVerificationWasSent.
  ///
  /// In en, this message translates to:
  /// **'Your verification was sent.'**
  String get yourVerificationWasSent;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @statementOfAccount.
  ///
  /// In en, this message translates to:
  /// **'Statement of Account'**
  String get statementOfAccount;

  /// No description provided for @statementOfAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly sales, fees and earnings'**
  String get statementOfAccountSubtitle;

  /// No description provided for @sellerAgreement.
  ///
  /// In en, this message translates to:
  /// **'Seller Agreement'**
  String get sellerAgreement;

  /// No description provided for @sellerAgreementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The rules for selling on BagsakAni'**
  String get sellerAgreementSubtitle;

  /// No description provided for @soaThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week so far'**
  String get soaThisWeek;

  /// No description provided for @soaPastStatements.
  ///
  /// In en, this message translates to:
  /// **'Past statements'**
  String get soaPastStatements;

  /// No description provided for @soaNoStatements.
  ///
  /// In en, this message translates to:
  /// **'No statements yet'**
  String get soaNoStatements;

  /// No description provided for @soaNoStatementsMessage.
  ///
  /// In en, this message translates to:
  /// **'A statement is made every Monday for the week before, once you have completed sales.'**
  String get soaNoStatementsMessage;

  /// No description provided for @soaCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load your statements'**
  String get soaCouldNotLoad;

  /// No description provided for @soaCompletedSales.
  ///
  /// In en, this message translates to:
  /// **'Completed sales'**
  String get soaCompletedSales;

  /// No description provided for @soaGrossSales.
  ///
  /// In en, this message translates to:
  /// **'Gross sales'**
  String get soaGrossSales;

  /// No description provided for @soaPlatformFees.
  ///
  /// In en, this message translates to:
  /// **'Platform fees'**
  String get soaPlatformFees;

  /// No description provided for @soaAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Refunds & adjustments'**
  String get soaAdjustments;

  /// No description provided for @soaOtherDeductions.
  ///
  /// In en, this message translates to:
  /// **'Other deductions'**
  String get soaOtherDeductions;

  /// No description provided for @soaNetEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net earnings'**
  String get soaNetEarnings;

  /// No description provided for @soaStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get soaStatusPending;

  /// No description provided for @soaStatusFinalized.
  ///
  /// In en, this message translates to:
  /// **'Finalized'**
  String get soaStatusFinalized;

  /// No description provided for @soaStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get soaStatusPaid;

  /// No description provided for @soaTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get soaTransactions;

  /// No description provided for @soaNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period.'**
  String get soaNoTransactions;

  /// No description provided for @soaDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get soaDownloadPdf;

  /// No description provided for @soaDeductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get soaDeductions;

  /// No description provided for @soaStatementNumber.
  ///
  /// In en, this message translates to:
  /// **'Statement no.'**
  String get soaStatementNumber;

  /// No description provided for @soaLate.
  ///
  /// In en, this message translates to:
  /// **'Recorded late'**
  String get soaLate;

  /// No description provided for @soaWeekRule.
  ///
  /// In en, this message translates to:
  /// **'Each week runs Monday 12:00 AM to Sunday 11:59 PM, Philippine time. Totals are calculated by BagsakAni from your completed orders.'**
  String get soaWeekRule;

  /// No description provided for @soaCannotDownload.
  ///
  /// In en, this message translates to:
  /// **'Could not download the PDF'**
  String get soaCannotDownload;

  /// No description provided for @soaViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get soaViewDetails;

  /// No description provided for @soaPayout.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get soaPayout;

  /// No description provided for @soaNotPaidYet.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get soaNotPaidYet;

  /// No description provided for @agreementCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to the BagsakAni Seller Agreement.'**
  String get agreementCheckbox;

  /// No description provided for @agreementAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept agreement'**
  String get agreementAccept;

  /// No description provided for @agreementScrollHint.
  ///
  /// In en, this message translates to:
  /// **'Scroll to the end of the agreement to continue.'**
  String get agreementScrollHint;

  /// No description provided for @agreementRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller Agreement required'**
  String get agreementRequiredTitle;

  /// No description provided for @agreementRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Please read and accept the BagsakAni Seller Agreement before you list products or handle orders.'**
  String get agreementRequiredMessage;

  /// No description provided for @agreementReadNow.
  ///
  /// In en, this message translates to:
  /// **'Read agreement'**
  String get agreementReadNow;

  /// No description provided for @agreementAcceptedSnack.
  ///
  /// In en, this message translates to:
  /// **'Thank you. You can now sell on BagsakAni.'**
  String get agreementAcceptedSnack;

  /// No description provided for @agreementUpdated.
  ///
  /// In en, this message translates to:
  /// **'The Seller Agreement was updated. Please review the new version.'**
  String get agreementUpdated;

  /// No description provided for @agreementNone.
  ///
  /// In en, this message translates to:
  /// **'No Seller Agreement is in effect right now.'**
  String get agreementNone;

  /// No description provided for @agreementCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load the Seller Agreement'**
  String get agreementCouldNotLoad;

  /// No description provided for @agreementWhatChanged.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get agreementWhatChanged;

  /// No description provided for @errSellerAgreementRequired.
  ///
  /// In en, this message translates to:
  /// **'Please read and accept the BagsakAni Seller Agreement before selling.'**
  String get errSellerAgreementRequired;

  /// No description provided for @soaGeneratedOn.
  ///
  /// In en, this message translates to:
  /// **'Generated {date}'**
  String soaGeneratedOn(Object? date);

  /// No description provided for @soaPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String soaPaidOn(Object? date);

  /// No description provided for @soaSellerIds.
  ///
  /// In en, this message translates to:
  /// **'Seller ID {sellerId} · Account ID {accountId}'**
  String soaSellerIds(Object? sellerId, Object? accountId);

  /// No description provided for @soaOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String soaOrderNumber(Object? number);

  /// No description provided for @soaCommissionRate.
  ///
  /// In en, this message translates to:
  /// **'Commission rate: {rate}%'**
  String soaCommissionRate(Object? rate);

  /// No description provided for @agreementVersionLine.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · Effective {date}'**
  String agreementVersionLine(Object? version, Object? date);

  /// No description provided for @agreementAcceptedOn.
  ///
  /// In en, this message translates to:
  /// **'You accepted version {version} on {date}.'**
  String agreementAcceptedOn(Object? version, Object? date);

  /// No description provided for @soaColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get soaColumnDate;

  /// No description provided for @soaColumnOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get soaColumnOrder;

  /// No description provided for @soaColumnItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get soaColumnItem;

  /// No description provided for @soaColumnQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get soaColumnQty;

  /// No description provided for @soaColumnGross.
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get soaColumnGross;

  /// No description provided for @soaColumnFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get soaColumnFee;

  /// No description provided for @soaColumnNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get soaColumnNet;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing saved information where available.'**
  String get offlineBanner;

  /// No description provided for @offlineNeedsInternet.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. This needs an internet connection. Try again when you\'re back online.'**
  String get offlineNeedsInternet;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @draftSavedOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device. Photos aren\'t included in drafts.'**
  String get draftSavedOnThisDevice;

  /// No description provided for @restoreSavedDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore your saved draft?'**
  String get restoreSavedDraftTitle;

  /// No description provided for @restoreSavedDraftBody.
  ///
  /// In en, this message translates to:
  /// **'You saved a product draft on {date}. Photos aren\'t saved in drafts, so add them again before publishing.'**
  String restoreSavedDraftBody(String date);

  /// No description provided for @restoreDraft.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreDraft;

  /// No description provided for @discardDraft.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get discardDraft;

  /// No description provided for @offlinePublishHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Save a draft and publish it when you\'re back online.'**
  String get offlinePublishHint;

  /// No description provided for @readAloud.
  ///
  /// In en, this message translates to:
  /// **'Read to me'**
  String get readAloud;

  /// No description provided for @readAloudStop.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get readAloudStop;

  /// No description provided for @readAloudSetting.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud button'**
  String get readAloudSetting;

  /// No description provided for @readAloudSettingHint.
  ///
  /// In en, this message translates to:
  /// **'A speaker button on each screen reads the main words aloud.'**
  String get readAloudSettingHint;

  /// No description provided for @readAloudSlow.
  ///
  /// In en, this message translates to:
  /// **'Speak slowly'**
  String get readAloudSlow;

  /// No description provided for @voiceInputUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available on this phone. Please type instead.'**
  String get voiceInputUnavailable;

  /// No description provided for @voiceNumberNotHeard.
  ///
  /// In en, this message translates to:
  /// **'No number heard. Please try again or use the number pad.'**
  String get voiceNumberNotHeard;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… tap to stop'**
  String get voiceListening;

  /// No description provided for @voiceSpeak.
  ///
  /// In en, this message translates to:
  /// **'Say it instead of typing'**
  String get voiceSpeak;

  /// No description provided for @numberPadDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get numberPadDelete;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kilo'**
  String get unitKg;

  /// No description provided for @unitSako.
  ///
  /// In en, this message translates to:
  /// **'sack'**
  String get unitSako;

  /// No description provided for @unitKaing.
  ///
  /// In en, this message translates to:
  /// **'basket'**
  String get unitKaing;

  /// No description provided for @unitTali.
  ///
  /// In en, this message translates to:
  /// **'bundle'**
  String get unitTali;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get unitPiece;

  /// No description provided for @unitTray.
  ///
  /// In en, this message translates to:
  /// **'tray'**
  String get unitTray;

  /// No description provided for @unitDozen.
  ///
  /// In en, this message translates to:
  /// **'dozen'**
  String get unitDozen;

  /// No description provided for @unitHead.
  ///
  /// In en, this message translates to:
  /// **'head'**
  String get unitHead;

  /// No description provided for @unitBanyera.
  ///
  /// In en, this message translates to:
  /// **'tub'**
  String get unitBanyera;

  /// No description provided for @unitCrate.
  ///
  /// In en, this message translates to:
  /// **'crate'**
  String get unitCrate;

  /// No description provided for @unitLiter.
  ///
  /// In en, this message translates to:
  /// **'liter'**
  String get unitLiter;

  /// No description provided for @sectorCrops.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get sectorCrops;

  /// No description provided for @sectorFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get sectorFish;

  /// No description provided for @sectorLivestock.
  ///
  /// In en, this message translates to:
  /// **'Livestock'**
  String get sectorLivestock;

  /// No description provided for @pickWhatYouSell.
  ///
  /// In en, this message translates to:
  /// **'What are you selling?'**
  String get pickWhatYouSell;

  /// No description provided for @pickTapAPicture.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture of your product.'**
  String get pickTapAPicture;

  /// No description provided for @pickSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search, or tap the microphone'**
  String get pickSearchHint;

  /// No description provided for @pickCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load the product list'**
  String get pickCouldNotLoad;

  /// No description provided for @pickNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try another word.'**
  String get pickNothingFound;

  /// No description provided for @freshCaughtJustNow.
  ///
  /// In en, this message translates to:
  /// **'Caught just now'**
  String get freshCaughtJustNow;

  /// No description provided for @freshCaughtHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Caught 1 hour ago} other{Caught {count} hours ago}}'**
  String freshCaughtHoursAgo(int count);

  /// No description provided for @freshCaughtDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Caught 1 day ago} other{Caught {count} days ago}}'**
  String freshCaughtDaysAgo(int count);

  /// No description provided for @freshHarvestedToday.
  ///
  /// In en, this message translates to:
  /// **'Harvested today'**
  String get freshHarvestedToday;

  /// No description provided for @freshHarvestedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Harvested yesterday'**
  String get freshHarvestedYesterday;

  /// No description provided for @freshHarvestedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Harvested 1 day ago} other{Harvested {count} days ago}}'**
  String freshHarvestedDaysAgo(int count);

  /// No description provided for @quickSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get quickSellTitle;

  /// No description provided for @quickSellPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted! Buyers near you can see it now.'**
  String get quickSellPosted;

  /// No description provided for @quickSellPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get quickSellPhotoTitle;

  /// No description provided for @quickSellPhotoHelp.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of what you are selling, today.'**
  String get quickSellPhotoHelp;

  /// No description provided for @quickSellWhatHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture of what you are selling.'**
  String get quickSellWhatHelp;

  /// No description provided for @quickSellHowMuchTitle.
  ///
  /// In en, this message translates to:
  /// **'How much do you have?'**
  String get quickSellHowMuchTitle;

  /// No description provided for @quickSellHowMuchHelp.
  ///
  /// In en, this message translates to:
  /// **'How much do you have? Pick the unit, then the number.'**
  String get quickSellHowMuchHelp;

  /// No description provided for @quickSellPriceHelp.
  ///
  /// In en, this message translates to:
  /// **'What is your price for each one?'**
  String get quickSellPriceHelp;

  /// No description provided for @quickSellDaPriceSpoken.
  ///
  /// In en, this message translates to:
  /// **'The DA market price today is'**
  String get quickSellDaPriceSpoken;

  /// No description provided for @quickSellYouReceiveSpoken.
  ///
  /// In en, this message translates to:
  /// **'You will receive'**
  String get quickSellYouReceiveSpoken;

  /// No description provided for @quickSellTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get quickSellTakePhoto;

  /// No description provided for @quickSellRetake.
  ///
  /// In en, this message translates to:
  /// **'Take again'**
  String get quickSellRetake;

  /// No description provided for @quickSellNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get quickSellNext;

  /// No description provided for @quickSellChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get quickSellChoose;

  /// No description provided for @quickSellChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get quickSellChange;

  /// No description provided for @quickSellPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get quickSellPost;

  /// No description provided for @quickSellWhenHarvested.
  ///
  /// In en, this message translates to:
  /// **'When was it harvested?'**
  String get quickSellWhenHarvested;

  /// No description provided for @quickSellWhenCaught.
  ///
  /// In en, this message translates to:
  /// **'When was it caught?'**
  String get quickSellWhenCaught;

  /// No description provided for @quickSellJustCaught.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get quickSellJustCaught;

  /// No description provided for @quickSellCaughtThisMorning.
  ///
  /// In en, this message translates to:
  /// **'This morning'**
  String get quickSellCaughtThisMorning;

  /// No description provided for @quickSellToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get quickSellToday;

  /// No description provided for @quickSellYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get quickSellYesterday;

  /// No description provided for @quickSellTwoDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'2 days ago'**
  String get quickSellTwoDaysAgo;

  /// No description provided for @quickSellPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Price for 1 {unit}'**
  String quickSellPriceTitle(String unit);

  /// No description provided for @quickSellNoDaPrice.
  ///
  /// In en, this message translates to:
  /// **'No DA price for this product today.'**
  String get quickSellNoDaPrice;

  /// No description provided for @quickSellAboveCeiling.
  ///
  /// In en, this message translates to:
  /// **'Above the legal price limit of {price}. Please lower your price.'**
  String quickSellAboveCeiling(String price);

  /// No description provided for @quickSellStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String quickSellStepOf(int step, int total);

  /// No description provided for @quickSellDaPrice.
  ///
  /// In en, this message translates to:
  /// **'DA market price: {range} per {unit}'**
  String quickSellDaPrice(String range, String unit);

  /// No description provided for @quickSellDaPriceDate.
  ///
  /// In en, this message translates to:
  /// **'DA report of {date}'**
  String quickSellDaPriceDate(String date);

  /// No description provided for @quickSellDaPriceOld.
  ///
  /// In en, this message translates to:
  /// **'No DA report today. Last report: {date}'**
  String quickSellDaPriceOld(String date);

  /// No description provided for @quickSellSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested farm price: {range}'**
  String quickSellSuggested(String range);

  /// No description provided for @quickSellSaleTotal.
  ///
  /// In en, this message translates to:
  /// **'Sale: {amount}'**
  String quickSellSaleTotal(String amount);

  /// No description provided for @quickSellCommission.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni {rate}: {amount}'**
  String quickSellCommission(String rate, String amount);

  /// No description provided for @quickSellYouReceive.
  ///
  /// In en, this message translates to:
  /// **'You receive {amount}'**
  String quickSellYouReceive(String amount);

  /// No description provided for @needsTitle.
  ///
  /// In en, this message translates to:
  /// **'What I need'**
  String get needsTitle;

  /// No description provided for @needsHelp.
  ///
  /// In en, this message translates to:
  /// **'Say what you need, even ahead of time. We look for farmers near you who have it.'**
  String get needsHelp;

  /// No description provided for @needsCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load your list'**
  String get needsCouldNotLoad;

  /// No description provided for @needsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Tap \"Add what I need\".'**
  String get needsEmpty;

  /// No description provided for @needsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add what I need'**
  String get needsAdd;

  /// No description provided for @needsAddHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick the product, how much, and when you need it.'**
  String get needsAddHelp;

  /// No description provided for @needsPickTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get needsPickTitle;

  /// No description provided for @needsWhen.
  ///
  /// In en, this message translates to:
  /// **'When do you need it?'**
  String get needsWhen;

  /// No description provided for @needsTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get needsTomorrow;

  /// No description provided for @needsIn3Days.
  ///
  /// In en, this message translates to:
  /// **'In 3 days'**
  String get needsIn3Days;

  /// No description provided for @needsNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get needsNextWeek;

  /// No description provided for @needsHowOften.
  ///
  /// In en, this message translates to:
  /// **'How often?'**
  String get needsHowOften;

  /// No description provided for @needsOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get needsOnce;

  /// No description provided for @needsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get needsWeekly;

  /// No description provided for @needsDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get needsDaily;

  /// No description provided for @needsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get needsSave;

  /// No description provided for @needsStatusLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking'**
  String get needsStatusLooking;

  /// No description provided for @needsStatusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly found'**
  String get needsStatusPartial;

  /// No description provided for @needsStatusMatched.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get needsStatusMatched;

  /// No description provided for @needsStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get needsStatusClosed;

  /// No description provided for @simpleHomeHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String simpleHomeHello(String name);

  /// No description provided for @simpleHomeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get simpleHomeQuestion;

  /// No description provided for @simpleHomeSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get simpleHomeSell;

  /// No description provided for @simpleHomeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get simpleHomeBuy;

  /// No description provided for @simpleHomeSellSpoken.
  ///
  /// In en, this message translates to:
  /// **'Green button: sell your harvest or catch.'**
  String get simpleHomeSellSpoken;

  /// No description provided for @simpleHomeBuySpoken.
  ///
  /// In en, this message translates to:
  /// **'Orange button: buy from farmers.'**
  String get simpleHomeBuySpoken;

  /// No description provided for @simpleHomeNeed.
  ///
  /// In en, this message translates to:
  /// **'What I need'**
  String get simpleHomeNeed;

  /// No description provided for @simpleHomeNeedHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us ahead, we find a farmer'**
  String get simpleHomeNeedHint;

  /// No description provided for @simpleHomeNeedSpoken.
  ///
  /// In en, this message translates to:
  /// **'What I need: tell us what you need and we find a farmer.'**
  String get simpleHomeNeedSpoken;

  /// No description provided for @simpleHomeHarvest.
  ///
  /// In en, this message translates to:
  /// **'My harvest'**
  String get simpleHomeHarvest;

  /// No description provided for @simpleHomeHarvestHint.
  ///
  /// In en, this message translates to:
  /// **'Your products and orders'**
  String get simpleHomeHarvestHint;

  /// No description provided for @simpleHomeHarvestSpoken.
  ///
  /// In en, this message translates to:
  /// **'My harvest: your products and orders.'**
  String get simpleHomeHarvestSpoken;

  /// No description provided for @readAloudPrice.
  ///
  /// In en, this message translates to:
  /// **'Price:'**
  String get readAloudPrice;

  /// No description provided for @readAloudPer.
  ///
  /// In en, this message translates to:
  /// **'per'**
  String get readAloudPer;

  /// No description provided for @readAloudSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller:'**
  String get readAloudSeller;

  /// No description provided for @buyHomeSpoken.
  ///
  /// In en, this message translates to:
  /// **'Tap a product picture to see it. To find a product, use the search box or the microphone.'**
  String get buyHomeSpoken;

  /// No description provided for @sellerDashboardSpoken.
  ///
  /// In en, this message translates to:
  /// **'This is your store. Tap Add product to sell something. Orders shows who bought from you.'**
  String get sellerDashboardSpoken;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @orUseYourEmail.
  ///
  /// In en, this message translates to:
  /// **'or use your email'**
  String get orUseYourEmail;

  /// No description provided for @useANewPasswordNotYourOldOne.
  ///
  /// In en, this message translates to:
  /// **'Use a new password, not your old one.'**
  String get useANewPasswordNotYourOldOne;

  /// No description provided for @finishYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Finish your profile'**
  String get finishYourProfile;

  /// No description provided for @finishYourProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us your name, your birthday, and if you want to buy or sell. You do this only once.'**
  String get finishYourProfileHint;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @useAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get useAnotherAccount;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmail;

  /// No description provided for @resetLinkSentMessage.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, we sent it a link. Open the link on this phone to set a new password.'**
  String get resetLinkSentMessage;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @sendTheLinkAgain.
  ///
  /// In en, this message translates to:
  /// **'Send the link again'**
  String get sendTheLinkAgain;

  /// No description provided for @setANewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get setANewPassword;

  /// No description provided for @setANewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Type your new password two times.'**
  String get setANewPasswordHint;

  /// No description provided for @phoneCheckedByTownOffice.
  ///
  /// In en, this message translates to:
  /// **'Your town agriculture office (MAO) checks your phone number when they verify you. No text message is needed.'**
  String get phoneCheckedByTownOffice;

  /// No description provided for @phoneNotCheckedYet.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet by your town office'**
  String get phoneNotCheckedYet;

  /// No description provided for @chatNumbersHiddenHint.
  ///
  /// In en, this message translates to:
  /// **'Contact details show after the first paid order. This keeps you safe.'**
  String get chatNumbersHiddenHint;

  /// No description provided for @chatContactHiddenWarning.
  ///
  /// In en, this message translates to:
  /// **'For your safety, contact details show after the first paid order.'**
  String get chatContactHiddenWarning;

  /// No description provided for @sukiBadge.
  ///
  /// In en, this message translates to:
  /// **'Suki'**
  String get sukiBadge;

  /// No description provided for @sukiBuyerLine.
  ///
  /// In en, this message translates to:
  /// **'You are a suki of this farm. The farmer pays a lower fee.'**
  String get sukiBuyerLine;

  /// No description provided for @sukiOrderLine.
  ///
  /// In en, this message translates to:
  /// **'Suki order · fee {rate}%'**
  String sukiOrderLine(String rate);

  /// No description provided for @deliveryDays.
  ///
  /// In en, this message translates to:
  /// **'Delivery days'**
  String get deliveryDays;

  /// No description provided for @deliveryDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the days you deliver or send orders. Buyers see this on your store.'**
  String get deliveryDaysHint;

  /// No description provided for @deliveryDaysNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet. Buyers do not see delivery days.'**
  String get deliveryDaysNotSet;

  /// No description provided for @setDeliveryDays.
  ///
  /// In en, this message translates to:
  /// **'Set delivery days'**
  String get setDeliveryDays;

  /// No description provided for @lastTimeToOrder.
  ///
  /// In en, this message translates to:
  /// **'Last time to order'**
  String get lastTimeToOrder;

  /// No description provided for @noLastTime.
  ///
  /// In en, this message translates to:
  /// **'No time limit'**
  String get noLastTime;

  /// No description provided for @theDayBefore.
  ///
  /// In en, this message translates to:
  /// **'The day before'**
  String get theDayBefore;

  /// No description provided for @theSameDay.
  ///
  /// In en, this message translates to:
  /// **'The same day'**
  String get theSameDay;

  /// No description provided for @deliveryDaysNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Short note (example: Pototan and Dingle only)'**
  String get deliveryDaysNoteLabel;

  /// No description provided for @removeTime.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get removeTime;

  /// No description provided for @deliveryDaysSaved.
  ///
  /// In en, this message translates to:
  /// **'Delivery days saved.'**
  String get deliveryDaysSaved;

  /// No description provided for @goodsPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos of the goods'**
  String get goodsPhotosTitle;

  /// No description provided for @goodsPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'The rider takes a photo when handing over your goods.'**
  String get goodsPhotosHint;

  /// No description provided for @goodsPickedUpAt.
  ///
  /// In en, this message translates to:
  /// **'Picked up {time}'**
  String goodsPickedUpAt(String time);

  /// No description provided for @goodsHandedOverAt.
  ///
  /// In en, this message translates to:
  /// **'Handed over {time}'**
  String goodsHandedOverAt(String time);

  /// No description provided for @goodsPickupPhotoWaiting.
  ///
  /// In en, this message translates to:
  /// **'Pickup photo: not yet'**
  String get goodsPickupPhotoWaiting;

  /// No description provided for @goodsHandoverPhotoWaiting.
  ///
  /// In en, this message translates to:
  /// **'Hand-over photo: not yet'**
  String get goodsHandoverPhotoWaiting;

  /// No description provided for @goodsPhotosNotNow.
  ///
  /// In en, this message translates to:
  /// **'Photos cannot load right now. Please try again later.'**
  String get goodsPhotosNotNow;

  /// No description provided for @salesRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales record'**
  String get salesRecordTitle;

  /// No description provided for @salesRecordHint.
  ///
  /// In en, this message translates to:
  /// **'A paper of your sales in BagsakAni, with a check code. Show it when you apply for a farm loan (like Landbank or ACPC) or a government farm program.'**
  String get salesRecordHint;

  /// No description provided for @salesRecordLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get salesRecordLastMonth;

  /// No description provided for @salesRecordThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get salesRecordThisYear;

  /// No description provided for @salesRecordLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get salesRecordLastYear;

  /// No description provided for @salesRecordSummary.
  ///
  /// In en, this message translates to:
  /// **'{period}: {total} from {orders} completed orders'**
  String salesRecordSummary(String period, String total, int orders);

  /// No description provided for @salesRecordCode.
  ///
  /// In en, this message translates to:
  /// **'Check code: {code}'**
  String salesRecordCode(String code);

  /// No description provided for @salesRecordCheckAt.
  ///
  /// In en, this message translates to:
  /// **'The lender or MAO can check it at {url}'**
  String salesRecordCheckAt(String url);

  /// No description provided for @salesRecordCouldNot.
  ///
  /// In en, this message translates to:
  /// **'Could not make the Sales record. Please try again.'**
  String get salesRecordCouldNot;

  /// No description provided for @verifiedSalesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verified sale (completed in the app)} other{{count} verified sales (completed in the app)}}'**
  String verifiedSalesCount(int count);

  /// No description provided for @sukiOrderedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have ordered here 1 time.} other{You have ordered here {count} times.}}'**
  String sukiOrderedTimes(int count);

  /// No description provided for @sukiOrdersToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more order to become a suki: the farm then pays a lower fee.} other{{count} more orders to become a suki: the farm then pays a lower fee.}}'**
  String sukiOrdersToGo(int count);

  /// No description provided for @protectionMoneyHeld.
  ///
  /// In en, this message translates to:
  /// **'Paid through BagsakAni: your money is held until you receive the goods.'**
  String get protectionMoneyHeld;

  /// No description provided for @protectionMoneyHeldOncePaid.
  ///
  /// In en, this message translates to:
  /// **'Once you pay through BagsakAni, your money is held until you receive the goods.'**
  String get protectionMoneyHeldOncePaid;

  /// No description provided for @protectionPhotos.
  ///
  /// In en, this message translates to:
  /// **'A photo at hand-over.'**
  String get protectionPhotos;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @assistedStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Store started by the MAO'**
  String get assistedStoreTitle;

  /// No description provided for @assistedStoreHint.
  ///
  /// In en, this message translates to:
  /// **'Your agriculture office can start your store with you. Type the code they gave you, check it, then confirm. Buyers see nothing until you confirm.'**
  String get assistedStoreHint;

  /// No description provided for @assistedStoreCode.
  ///
  /// In en, this message translates to:
  /// **'Code from the MAO'**
  String get assistedStoreCode;

  /// No description provided for @assistedStoreOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get assistedStoreOpen;

  /// No description provided for @assistedStoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, this is my store'**
  String get assistedStoreConfirm;

  /// No description provided for @assistedStoreConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed. Your store and products are now under your account. BagsakAni checks new stores before buyers see them.'**
  String get assistedStoreConfirmed;

  /// No description provided for @assistedStoreNotFound.
  ///
  /// In en, this message translates to:
  /// **'No store waits under this code. Check the code with your MAO.'**
  String get assistedStoreNotFound;

  /// No description provided for @priceChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Price changed'**
  String get priceChangedTitle;

  /// No description provided for @priceChangedPrompt.
  ///
  /// In en, this message translates to:
  /// **'The farmer changed the price. Continue?'**
  String get priceChangedPrompt;

  /// No description provided for @priceChangedLine.
  ///
  /// In en, this message translates to:
  /// **'{product}: {oldPrice} → {newPrice} per {unit}'**
  String priceChangedLine(
    String product,
    String oldPrice,
    String newPrice,
    String unit,
  );

  /// No description provided for @priceChangedContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get priceChangedContinue;

  /// No description provided for @priceSavingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Good news: the price went down'**
  String get priceSavingsTitle;

  /// No description provided for @sizeOrGrade.
  ///
  /// In en, this message translates to:
  /// **'Size or grade'**
  String get sizeOrGrade;

  /// No description provided for @optionalAddSizeOrGradeChoices.
  ///
  /// In en, this message translates to:
  /// **'Optional: add sizes or grades (like Small / Medium / Large fish, Class A / Class B mango, or rice grades), each with its own stock and price.'**
  String get optionalAddSizeOrGradeChoices;

  /// No description provided for @sizeOrGradeHint.
  ///
  /// In en, this message translates to:
  /// **'Size or grade (e.g. Small, Class A, Sinandomeng)'**
  String get sizeOrGradeHint;

  /// No description provided for @optionNeedsSizeOrGrade.
  ///
  /// In en, this message translates to:
  /// **'Option {i} needs a size or grade.'**
  String optionNeedsSizeOrGrade(Object? i);

  /// No description provided for @pricedByWeightNotice.
  ///
  /// In en, this message translates to:
  /// **'Priced by weight: final price after the farmer weighs it. You only pay for what you get.'**
  String get pricedByWeightNotice;

  /// No description provided for @approveExtraWeight.
  ///
  /// In en, this message translates to:
  /// **'Approve extra'**
  String get approveExtraWeight;

  /// No description provided for @keepOrderedWeight.
  ///
  /// In en, this message translates to:
  /// **'Send ordered amount'**
  String get keepOrderedWeight;

  /// No description provided for @checkoutGoods.
  ///
  /// In en, this message translates to:
  /// **'Goods'**
  String get checkoutGoods;

  /// No description provided for @checkoutDeliveryLine.
  ///
  /// In en, this message translates to:
  /// **'Delivery (BagsakAni Delivery)'**
  String get checkoutDeliveryLine;

  /// No description provided for @checkoutDeliveryNotPriced.
  ///
  /// In en, this message translates to:
  /// **'Shown after you pin your place'**
  String get checkoutDeliveryNotPriced;

  /// No description provided for @checkoutServiceFeeLine.
  ///
  /// In en, this message translates to:
  /// **'Service fee (BagsakAni Delivery)'**
  String get checkoutServiceFeeLine;

  /// No description provided for @checkoutServiceFeeExplain.
  ///
  /// In en, this message translates to:
  /// **'Tracking, a photo at hand-over, and payment protection.'**
  String get checkoutServiceFeeExplain;

  /// No description provided for @receiptDeliveryCollectedOnBehalf.
  ///
  /// In en, this message translates to:
  /// **'Delivery money is collected on behalf of BagsakAni Delivery.'**
  String get receiptDeliveryCollectedOnBehalf;

  /// No description provided for @quickSellFarmgate.
  ///
  /// In en, this message translates to:
  /// **'Traders usually pay: {price} per {unit}'**
  String quickSellFarmgate(String price, String unit);

  /// No description provided for @quickSellYouKeep.
  ///
  /// In en, this message translates to:
  /// **'You keep {price} per {unit} after the BagsakAni fee'**
  String quickSellYouKeep(String price, String unit);

  /// No description provided for @quickSellSrp.
  ///
  /// In en, this message translates to:
  /// **'Government SRP (most you may charge): {price} per {unit}'**
  String quickSellSrp(String price, String unit);

  /// No description provided for @productMarketCompare.
  ///
  /// In en, this message translates to:
  /// **'Market price {market} per {unit}. You save {save}.'**
  String productMarketCompare(String market, String unit, String save);

  /// No description provided for @productConditionNote.
  ///
  /// In en, this message translates to:
  /// **'From the farmer: {note}'**
  String productConditionNote(String note);

  /// No description provided for @checkoutReviewedTick.
  ///
  /// In en, this message translates to:
  /// **'I checked my order and the notes above.'**
  String get checkoutReviewedTick;

  /// No description provided for @checkoutBeforeYouOrder.
  ///
  /// In en, this message translates to:
  /// **'Before you order'**
  String get checkoutBeforeYouOrder;

  /// No description provided for @checkoutKeeps.
  ///
  /// In en, this message translates to:
  /// **'{name}: {keeps}'**
  String checkoutKeeps(String name, String keeps);

  /// No description provided for @payToAccount.
  ///
  /// In en, this message translates to:
  /// **'Pay to account (GCash)'**
  String get payToAccount;

  /// No description provided for @payToAccountSend.
  ///
  /// In en, this message translates to:
  /// **'Send {amount} to {name}, {number}'**
  String payToAccountSend(String amount, String name, String number);

  /// No description provided for @payToAccountReference.
  ///
  /// In en, this message translates to:
  /// **'Reference number on your receipt'**
  String get payToAccountReference;

  /// No description provided for @payToAccountReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add a photo of the receipt'**
  String get payToAccountReceipt;

  /// No description provided for @payToAccountReferenceMissing.
  ///
  /// In en, this message translates to:
  /// **'Type the reference number from your GCash receipt.'**
  String get payToAccountReferenceMissing;

  /// No description provided for @payToAccountReceiptMissing.
  ///
  /// In en, this message translates to:
  /// **'Add a photo of your GCash receipt first.'**
  String get payToAccountReceiptMissing;

  /// No description provided for @payToAccountSubmit.
  ///
  /// In en, this message translates to:
  /// **'I sent the money'**
  String get payToAccountSubmit;

  /// No description provided for @payToAccountChecking.
  ///
  /// In en, this message translates to:
  /// **'Thank you. BagsakAni staff are checking your payment.'**
  String get payToAccountChecking;

  /// Shown after a farmer sends proof of his SmartPath Delivery subscription payment; SmartPath (not BagsakAni) checks it.
  ///
  /// In en, this message translates to:
  /// **'Thank you. SmartPath is checking your payment.'**
  String get payToAccountCheckingSmartPath;

  /// No description provided for @farmerOwes.
  ///
  /// In en, this message translates to:
  /// **'You owe BagsakAni {amount} from cash sales'**
  String farmerOwes(String amount);

  /// No description provided for @farmerOwesBlocked.
  ///
  /// In en, this message translates to:
  /// **'Cash orders are paused until you pay.'**
  String get farmerOwesBlocked;

  /// No description provided for @farmerPayWhatIOwe.
  ///
  /// In en, this message translates to:
  /// **'Pay what I owe'**
  String get farmerPayWhatIOwe;

  /// No description provided for @seatPayMonth.
  ///
  /// In en, this message translates to:
  /// **'Pay 1 month: {amount}'**
  String seatPayMonth(String amount);

  /// No description provided for @productConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Honest note about the goods'**
  String get productConditionLabel;

  /// No description provided for @productConditionHint.
  ///
  /// In en, this message translates to:
  /// **'Size, small marks, ripeness. Buyers read this before they order.'**
  String get productConditionHint;

  /// No description provided for @payToAccountCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Write this code in the GCash message:'**
  String get payToAccountCodeLabel;

  /// No description provided for @payToAccountPayBy.
  ///
  /// In en, this message translates to:
  /// **'Send it by {time}. After that, this payment closes.'**
  String payToAccountPayBy(String time);

  /// No description provided for @payToAccountNumberWord.
  ///
  /// In en, this message translates to:
  /// **'number'**
  String get payToAccountNumberWord;

  /// No description provided for @payToAccountCodeWord.
  ///
  /// In en, this message translates to:
  /// **'code'**
  String get payToAccountCodeWord;

  /// No description provided for @womenMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Katahum member'**
  String get womenMemberTitle;

  /// No description provided for @womenMemberHow.
  ///
  /// In en, this message translates to:
  /// **'In the Katahum app, open Me > Link BagsakAni. Type the code it shows here.'**
  String get womenMemberHow;

  /// No description provided for @womenMemberCode.
  ///
  /// In en, this message translates to:
  /// **'Code from Katahum'**
  String get womenMemberCode;

  /// No description provided for @womenMemberLink.
  ///
  /// In en, this message translates to:
  /// **'Link my membership'**
  String get womenMemberLink;

  /// No description provided for @womenMemberBenefit.
  ///
  /// In en, this message translates to:
  /// **'You get {percent}% off every order. {wow}% of what you buy goes to your group\'s WoWFund.'**
  String womenMemberBenefit(String percent, String wow);

  /// No description provided for @womenMemberInactive.
  ///
  /// In en, this message translates to:
  /// **'Linked, but your membership is not active now. Ask your coordinator.'**
  String get womenMemberInactive;

  /// No description provided for @womenMemberUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get womenMemberUnlink;

  /// No description provided for @checkoutMemberDiscount.
  ///
  /// In en, this message translates to:
  /// **'Member discount ({percent}%)'**
  String checkoutMemberDiscount(String percent);

  /// No description provided for @beforeYouOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you order'**
  String get beforeYouOrderTitle;

  /// No description provided for @beforeYouOrderFresh.
  ///
  /// In en, this message translates to:
  /// **'Most goods are fresh. Use them within the days shown and keep them cool.'**
  String get beforeYouOrderFresh;

  /// No description provided for @beforeYouOrderReport.
  ///
  /// In en, this message translates to:
  /// **'Check your order when it arrives. Spoiled, wrong or short? Report it with a photo within {hours} hours.'**
  String beforeYouOrderReport(String hours);

  /// No description provided for @beforeYouOrderNoChange.
  ///
  /// In en, this message translates to:
  /// **'Changing your mind is not a reason for a refund.'**
  String get beforeYouOrderNoChange;

  /// No description provided for @farmerNote.
  ///
  /// In en, this message translates to:
  /// **'Farmer\'s note: {note}'**
  String farmerNote(String note);

  /// No description provided for @seatTitle.
  ///
  /// In en, this message translates to:
  /// **'SmartPath Delivery subscription'**
  String get seatTitle;

  /// No description provided for @seatPerk.
  ///
  /// In en, this message translates to:
  /// **'Deliver with your own vehicle. Your products show first in the market.'**
  String get seatPerk;

  /// No description provided for @seatActiveUntil.
  ///
  /// In en, this message translates to:
  /// **'On until {date}. Your products show first.'**
  String seatActiveUntil(String date);

  /// No description provided for @seatStartFree.
  ///
  /// In en, this message translates to:
  /// **'Start my free month'**
  String get seatStartFree;

  /// No description provided for @seatStarted.
  ///
  /// In en, this message translates to:
  /// **'Your free month has started.'**
  String get seatStarted;

  /// No description provided for @sellerWaitingForPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get sellerWaitingForPayment;

  /// No description provided for @sellerWaitingForPaymentHelp.
  ///
  /// In en, this message translates to:
  /// **'The buyer has not paid yet. Do not pick or pack until BagsakAni confirms the payment.'**
  String get sellerWaitingForPaymentHelp;

  /// No description provided for @cfHowEachFarmComes.
  ///
  /// In en, this message translates to:
  /// **'How each farm\'s goods reach you'**
  String get cfHowEachFarmComes;

  /// No description provided for @cfPinFirst.
  ///
  /// In en, this message translates to:
  /// **'Pin your place on the map to see the delivery price.'**
  String get cfPinFirst;

  /// No description provided for @cfLoadingPrices.
  ///
  /// In en, this message translates to:
  /// **'Getting the delivery prices...'**
  String get cfLoadingPrices;

  /// No description provided for @cfPickupFree.
  ///
  /// In en, this message translates to:
  /// **'I\'ll pick it up at the farm - Free'**
  String get cfPickupFree;

  /// No description provided for @cfAsap.
  ///
  /// In en, this message translates to:
  /// **'As soon as possible - {fee}'**
  String cfAsap(String fee);

  /// No description provided for @cfDeliveryDay.
  ///
  /// In en, this message translates to:
  /// **'Delivery day {day} - {fee}'**
  String cfDeliveryDay(String day, String fee);

  /// No description provided for @cfFarmerDelivery.
  ///
  /// In en, this message translates to:
  /// **'Farmer\'s delivery - {fee}'**
  String cfFarmerDelivery(String fee);

  /// No description provided for @cfByFarmer.
  ///
  /// In en, this message translates to:
  /// **'Delivered by the farmer'**
  String get cfByFarmer;

  /// No description provided for @cfByGroup.
  ///
  /// In en, this message translates to:
  /// **'Delivered by {group} group\'s rider'**
  String cfByGroup(String group);

  /// No description provided for @cfByRider.
  ///
  /// In en, this message translates to:
  /// **'Delivered by a BagsakAni Delivery rider'**
  String get cfByRider;

  /// No description provided for @cfNoDelivery.
  ///
  /// In en, this message translates to:
  /// **'No delivery for this farm right now. Pick it up at the farm.'**
  String get cfNoDelivery;

  /// No description provided for @cfPriceNote.
  ///
  /// In en, this message translates to:
  /// **'The price is for this trip, from the farm to your pin. You pay after the delivery is accepted.'**
  String get cfPriceNote;

  /// No description provided for @cfDeliveryOption.
  ///
  /// In en, this message translates to:
  /// **'Delivery: price per farm'**
  String get cfDeliveryOption;

  /// No description provided for @cfDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Each farm shows its price after you pin your place'**
  String get cfDeliverySubtitle;

  /// No description provided for @cfWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the delivery to be confirmed'**
  String get cfWaitingTitle;

  /// No description provided for @cfWaitingBy.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the delivery to be confirmed (by {time})'**
  String cfWaitingBy(String time);

  /// No description provided for @cfWaitingHelp.
  ///
  /// In en, this message translates to:
  /// **'You pay once the delivery is accepted. We tell you when.'**
  String get cfWaitingHelp;

  /// No description provided for @cfAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted: {window}'**
  String cfAccepted(String window);

  /// No description provided for @cfRider.
  ///
  /// In en, this message translates to:
  /// **'Rider: {name}'**
  String cfRider(String name);

  /// No description provided for @cfSentToRider.
  ///
  /// In en, this message translates to:
  /// **'On its way to the rider'**
  String get cfSentToRider;

  /// No description provided for @cfRiderAtFarm.
  ///
  /// In en, this message translates to:
  /// **'The rider is at the farm'**
  String get cfRiderAtFarm;

  /// No description provided for @cfOnTheWayToYou.
  ///
  /// In en, this message translates to:
  /// **'Picked up - on the way to you'**
  String get cfOnTheWayToYou;

  /// No description provided for @cfDeliveredToYou.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get cfDeliveredToYou;

  /// No description provided for @cfHandoverCode.
  ///
  /// In en, this message translates to:
  /// **'Give this code to the rider when you get your goods:'**
  String get cfHandoverCode;

  /// No description provided for @cfTextCodeTo.
  ///
  /// In en, this message translates to:
  /// **'Text the code to {name}'**
  String cfTextCodeTo(String name);

  /// No description provided for @cfBecamePickup.
  ///
  /// In en, this message translates to:
  /// **'Pick up at the farm'**
  String get cfBecamePickup;

  /// No description provided for @cfPickupInstead.
  ///
  /// In en, this message translates to:
  /// **'I\'ll pick it up at the farm instead'**
  String get cfPickupInstead;

  /// No description provided for @cfPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now {amount}'**
  String cfPayNow(String amount);

  /// No description provided for @cfPayBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by {time}, or the order is cancelled.'**
  String cfPayBy(String time);

  /// No description provided for @cfPlacedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Order placed. You pay once the delivery is accepted.'**
  String get cfPlacedWaiting;

  /// No description provided for @cfMyDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Open my deliveries'**
  String get cfMyDeliveries;

  /// No description provided for @cfMyDeliveriesHelp.
  ///
  /// In en, this message translates to:
  /// **'Accept your deliveries and set the time on the SmartPath Delivery website.'**
  String get cfMyDeliveriesHelp;

  /// No description provided for @cfToAccept.
  ///
  /// In en, this message translates to:
  /// **'{count} to accept'**
  String cfToAccept(String count);

  /// No description provided for @cfLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open your deliveries. Try again.'**
  String get cfLinkFailed;

  /// No description provided for @stockAvailable.
  ///
  /// In en, this message translates to:
  /// **'{qty} {unit} available'**
  String stockAvailable(String qty, String unit);

  /// No description provided for @stockOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {qty} {unit} left'**
  String stockOnlyLeft(String qty, String unit);

  /// No description provided for @stockSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get stockSoldOut;

  /// No description provided for @stockSoldOutFarmer.
  ///
  /// In en, this message translates to:
  /// **'Sold out - add stock to show it again'**
  String get stockSoldOutFarmer;

  /// No description provided for @stockHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many do you have?'**
  String get stockHowMany;

  /// No description provided for @ftWalkInSale.
  ///
  /// In en, this message translates to:
  /// **'Walk-in sale'**
  String get ftWalkInSale;

  /// No description provided for @ftWalkInSaleHelp.
  ///
  /// In en, this message translates to:
  /// **'Sell to someone who came to your farm. It comes out of the same stock.'**
  String get ftWalkInSaleHelp;

  /// No description provided for @ftNoFeeNote.
  ///
  /// In en, this message translates to:
  /// **'No BagsakAni fee on walk-in sales.'**
  String get ftNoFeeNote;

  /// No description provided for @ftChooseProducts.
  ///
  /// In en, this message translates to:
  /// **'Tap what they are buying'**
  String get ftChooseProducts;

  /// No description provided for @ftNothingInStock.
  ///
  /// In en, this message translates to:
  /// **'Nothing in stock. Add stock to your products first.'**
  String get ftNothingInStock;

  /// No description provided for @ftQuantity.
  ///
  /// In en, this message translates to:
  /// **'How many ({unit})'**
  String ftQuantity(String unit);

  /// No description provided for @ftPriceEach.
  ///
  /// In en, this message translates to:
  /// **'Price per {unit}'**
  String ftPriceEach(String unit);

  /// No description provided for @ftBuyerName.
  ///
  /// In en, this message translates to:
  /// **'Buyer\'s name (optional)'**
  String get ftBuyerName;

  /// No description provided for @ftTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {amount}'**
  String ftTotal(String amount);

  /// No description provided for @ftRecordSale.
  ///
  /// In en, this message translates to:
  /// **'Record sale'**
  String get ftRecordSale;

  /// No description provided for @ftSaleRecorded.
  ///
  /// In en, this message translates to:
  /// **'Sale recorded'**
  String get ftSaleRecorded;

  /// No description provided for @ftCopyReceipt.
  ///
  /// In en, this message translates to:
  /// **'Copy receipt'**
  String get ftCopyReceipt;

  /// No description provided for @ftTextReceipt.
  ///
  /// In en, this message translates to:
  /// **'Send by text'**
  String get ftTextReceipt;

  /// No description provided for @ftReceiptCopied.
  ///
  /// In en, this message translates to:
  /// **'Receipt copied'**
  String get ftReceiptCopied;

  /// No description provided for @ftNewSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get ftNewSale;

  /// No description provided for @ftWalkInsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Walk-in sales this month'**
  String get ftWalkInsThisMonth;

  /// No description provided for @ftWalkInTag.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get ftWalkInTag;

  /// No description provided for @ftStockHistory.
  ///
  /// In en, this message translates to:
  /// **'Stock history'**
  String get ftStockHistory;

  /// No description provided for @ftStockNow.
  ///
  /// In en, this message translates to:
  /// **'In stock now: {qty} {unit}'**
  String ftStockNow(String qty, String unit);

  /// No description provided for @ftAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get ftAddStock;

  /// No description provided for @ftRecordSpoiled.
  ///
  /// In en, this message translates to:
  /// **'Record spoiled or damaged'**
  String get ftRecordSpoiled;

  /// No description provided for @ftCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'Correct the count'**
  String get ftCorrectCount;

  /// No description provided for @ftWhyNote.
  ///
  /// In en, this message translates to:
  /// **'Why? (for example: counted again)'**
  String get ftWhyNote;

  /// No description provided for @ftNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get ftNoteOptional;

  /// No description provided for @ftHowManyNow.
  ///
  /// In en, this message translates to:
  /// **'How many do you have now?'**
  String get ftHowManyNow;

  /// No description provided for @ftChooseOption.
  ///
  /// In en, this message translates to:
  /// **'Which option?'**
  String get ftChooseOption;

  /// No description provided for @ftNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No changes yet.'**
  String get ftNoHistory;

  /// No description provided for @ftReasonFirst.
  ///
  /// In en, this message translates to:
  /// **'First stock'**
  String get ftReasonFirst;

  /// No description provided for @ftReasonAdded.
  ///
  /// In en, this message translates to:
  /// **'Added stock'**
  String get ftReasonAdded;

  /// No description provided for @ftReasonOrder.
  ///
  /// In en, this message translates to:
  /// **'Online order {order}'**
  String ftReasonOrder(String order);

  /// No description provided for @ftReasonReturned.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled, stock back {order}'**
  String ftReasonReturned(String order);

  /// No description provided for @ftReasonWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in sale {number}'**
  String ftReasonWalkIn(String number);

  /// No description provided for @ftReasonSpoiled.
  ///
  /// In en, this message translates to:
  /// **'Spoiled or damaged'**
  String get ftReasonSpoiled;

  /// No description provided for @ftReasonCorrected.
  ///
  /// In en, this message translates to:
  /// **'Count corrected'**
  String get ftReasonCorrected;

  /// No description provided for @ftReasonEdited.
  ///
  /// In en, this message translates to:
  /// **'Changed on the product form'**
  String get ftReasonEdited;

  /// No description provided for @ftReasonHeld.
  ///
  /// In en, this message translates to:
  /// **'Reserved by a buyer'**
  String get ftReasonHeld;

  /// No description provided for @ftReasonHoldBack.
  ///
  /// In en, this message translates to:
  /// **'Reservation ended, stock back'**
  String get ftReasonHoldBack;

  /// No description provided for @ftReasonHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest came in'**
  String get ftReasonHarvest;

  /// No description provided for @ftByFarmer.
  ///
  /// In en, this message translates to:
  /// **'by you'**
  String get ftByFarmer;

  /// No description provided for @ftByStaff.
  ///
  /// In en, this message translates to:
  /// **'by BagsakAni staff'**
  String get ftByStaff;

  /// No description provided for @ftByBuyer.
  ///
  /// In en, this message translates to:
  /// **'by a buyer'**
  String get ftByBuyer;

  /// No description provided for @ftByApp.
  ///
  /// In en, this message translates to:
  /// **'by BagsakAni'**
  String get ftByApp;

  /// No description provided for @ftMoneyBook.
  ///
  /// In en, this message translates to:
  /// **'Money book'**
  String get ftMoneyBook;

  /// No description provided for @ftMoneyBookHelp.
  ///
  /// In en, this message translates to:
  /// **'What came in, what went out, and your profit each month.'**
  String get ftMoneyBookHelp;

  /// No description provided for @ftOnlineSales.
  ///
  /// In en, this message translates to:
  /// **'Online sales ({count} orders)'**
  String ftOnlineSales(String count);

  /// No description provided for @ftWalkInSales.
  ///
  /// In en, this message translates to:
  /// **'Walk-in sales ({count})'**
  String ftWalkInSales(String count);

  /// No description provided for @ftFees.
  ///
  /// In en, this message translates to:
  /// **'BagsakAni fees'**
  String get ftFees;

  /// No description provided for @ftSeat.
  ///
  /// In en, this message translates to:
  /// **'Delivery seat'**
  String get ftSeat;

  /// No description provided for @ftExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get ftExpenses;

  /// No description provided for @ftProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get ftProfit;

  /// No description provided for @ftLoss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get ftLoss;

  /// No description provided for @ftAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get ftAddExpense;

  /// No description provided for @ftNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month.'**
  String get ftNoExpenses;

  /// No description provided for @ftAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (₱)'**
  String get ftAmount;

  /// No description provided for @ftDay.
  ///
  /// In en, this message translates to:
  /// **'Day: {day}'**
  String ftDay(String day);

  /// No description provided for @ftReceiptPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add receipt photo (optional)'**
  String get ftReceiptPhoto;

  /// No description provided for @ftPhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get ftPhotoAdded;

  /// No description provided for @ftCatSeeds.
  ///
  /// In en, this message translates to:
  /// **'Seeds and seedlings'**
  String get ftCatSeeds;

  /// No description provided for @ftCatFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer and spray'**
  String get ftCatFertilizer;

  /// No description provided for @ftCatTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport and fuel'**
  String get ftCatTransport;

  /// No description provided for @ftCatPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get ftCatPackaging;

  /// No description provided for @ftCatLabor.
  ///
  /// In en, this message translates to:
  /// **'Labor'**
  String get ftCatLabor;

  /// No description provided for @ftCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get ftCatOther;

  /// No description provided for @ftPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get ftPrevMonth;

  /// No description provided for @ftNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get ftNextMonth;

  /// No description provided for @ftCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load. Check your internet and try again.'**
  String get ftCouldNotLoad;

  /// No description provided for @ftFarmTools.
  ///
  /// In en, this message translates to:
  /// **'Farm tools'**
  String get ftFarmTools;

  /// No description provided for @guideNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here? Show me how (2 minutes)'**
  String get guideNewHere;

  /// No description provided for @guideLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get guideLater;

  /// No description provided for @guideHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get guideHowItWorks;

  /// No description provided for @guideHowItWorksHelp.
  ///
  /// In en, this message translates to:
  /// **'Short guides. Tap one to see it again.'**
  String get guideHowItWorksHelp;

  /// No description provided for @guideStepOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String guideStepOf(String n, String total);

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get guideSkip;

  /// No description provided for @guideFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get guideFinish;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'Done! You can replay this any time in Settings > How it works.'**
  String get guideDone;

  /// No description provided for @guideExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get guideExample;

  /// No description provided for @guideWeWontPress.
  ///
  /// In en, this message translates to:
  /// **'We will not press this for you.'**
  String get guideWeWontPress;

  /// No description provided for @guideForBuyers.
  ///
  /// In en, this message translates to:
  /// **'For buyers'**
  String get guideForBuyers;

  /// No description provided for @guideForFarmers.
  ///
  /// In en, this message translates to:
  /// **'For farmers'**
  String get guideForFarmers;

  /// No description provided for @guideForOwnVehicle.
  ///
  /// In en, this message translates to:
  /// **'For farmers with their own vehicle'**
  String get guideForOwnVehicle;

  /// No description provided for @guideFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get guideFinished;

  /// No description provided for @guideBuyerOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order, delivery or pick up'**
  String get guideBuyerOrderTitle;

  /// No description provided for @guideQuickSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell with Quick Sell'**
  String get guideQuickSellTitle;

  /// No description provided for @guideDeliveriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept deliveries'**
  String get guideDeliveriesTitle;

  /// No description provided for @guideWalkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Walk-in sale'**
  String get guideWalkInTitle;

  /// No description provided for @guideSpoiledTitle.
  ///
  /// In en, this message translates to:
  /// **'Record spoiled stock'**
  String get guideSpoiledTitle;

  /// No description provided for @guideMoneyBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Money book'**
  String get guideMoneyBookTitle;

  /// No description provided for @gBuy1.
  ///
  /// In en, this message translates to:
  /// **'Find food near you here. Type a name, like tomato.'**
  String get gBuy1;

  /// No description provided for @gBuy2.
  ///
  /// In en, this message translates to:
  /// **'Tap a product to see the price, how many are left and when it was harvested.'**
  String get gBuy2;

  /// No description provided for @gBuy3.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to cart. Then open your cart here and tap Checkout.'**
  String get gBuy3;

  /// No description provided for @gBuy4.
  ///
  /// In en, this message translates to:
  /// **'For each farm choose: pick it up at the farm (free), the delivery day, or as soon as possible. You see the price before you order.'**
  String get gBuy4;

  /// No description provided for @gBuy5.
  ///
  /// In en, this message translates to:
  /// **'Then wait a little: the farm or the rider accepts and sets the time. You pay once, with Pay now. If no one can deliver, it becomes pick up.'**
  String get gBuy5;

  /// No description provided for @gBuy6.
  ///
  /// In en, this message translates to:
  /// **'Your orders are in Orders, at the bottom of the screen. Check the goods when they arrive.'**
  String get gBuy6;

  /// No description provided for @gQs1.
  ///
  /// In en, this message translates to:
  /// **'Tap here and take a photo of what you are selling today.'**
  String get gQs1;

  /// No description provided for @gQs2.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture of what it is, then type how many you have.'**
  String get gQs2;

  /// No description provided for @gQs3.
  ///
  /// In en, this message translates to:
  /// **'Check the price. BagsakAni shows the market price to help you.'**
  String get gQs3;

  /// No description provided for @gQs4.
  ///
  /// In en, this message translates to:
  /// **'Tap Post. Buyers near you see it right away.'**
  String get gQs4;

  /// No description provided for @gDel1.
  ///
  /// In en, this message translates to:
  /// **'When a buyer wants delivery, you get a notice.'**
  String get gDel1;

  /// No description provided for @gDel2.
  ///
  /// In en, this message translates to:
  /// **'Tap Open my deliveries. It opens the SmartPath Delivery website, already signed in.'**
  String get gDel2;

  /// No description provided for @gDel3.
  ///
  /// In en, this message translates to:
  /// **'Accept and set the time. If you cannot go, tap Not available: the buyer picks it up instead.'**
  String get gDel3;

  /// No description provided for @gDel4.
  ///
  /// In en, this message translates to:
  /// **'The buyer pays after you accept. Go only when it says paid.'**
  String get gDel4;

  /// No description provided for @gWalk1.
  ///
  /// In en, this message translates to:
  /// **'Use this when someone buys at your farm. It takes from the same stock as the app.'**
  String get gWalk1;

  /// No description provided for @gWalk2.
  ///
  /// In en, this message translates to:
  /// **'Tap what they buy, type how many and the price.'**
  String get gWalk2;

  /// No description provided for @gWalk3.
  ///
  /// In en, this message translates to:
  /// **'Check the total, then tap Record sale.'**
  String get gWalk3;

  /// No description provided for @gWalk4.
  ///
  /// In en, this message translates to:
  /// **'Send the receipt by text, or copy it.'**
  String get gWalk4;

  /// No description provided for @gWalk5.
  ///
  /// In en, this message translates to:
  /// **'Your walk-in sales this month. No BagsakAni fee on these.'**
  String get gWalk5;

  /// No description provided for @gSp1.
  ///
  /// In en, this message translates to:
  /// **'This is how many you have now.'**
  String get gSp1;

  /// No description provided for @gSp2.
  ///
  /// In en, this message translates to:
  /// **'Some went bad? Tap here and type how many. Buyers will not order what you do not have.'**
  String get gSp2;

  /// No description provided for @gSp3.
  ///
  /// In en, this message translates to:
  /// **'Counted again and the number is different? Tap here and write why.'**
  String get gSp3;

  /// No description provided for @gSp4.
  ///
  /// In en, this message translates to:
  /// **'Every change is listed here: who, when and why.'**
  String get gSp4;

  /// No description provided for @gMb1.
  ///
  /// In en, this message translates to:
  /// **'Money in: online sales and walk-in sales. Money out: BagsakAni fees, delivery seat and expenses.'**
  String get gMb1;

  /// No description provided for @gMb2.
  ///
  /// In en, this message translates to:
  /// **'This is your profit (or loss) for the month.'**
  String get gMb2;

  /// No description provided for @gMb3.
  ///
  /// In en, this message translates to:
  /// **'Add what you spent: seeds, fertilizer, transport, packaging, labor.'**
  String get gMb3;

  /// No description provided for @gMb4.
  ///
  /// In en, this message translates to:
  /// **'Use the arrows to see other months.'**
  String get gMb4;

  /// No description provided for @guideShowMe.
  ///
  /// In en, this message translates to:
  /// **'Show me how'**
  String get guideShowMe;

  /// No description provided for @cfRiderCode.
  ///
  /// In en, this message translates to:
  /// **'Get my rider code'**
  String get cfRiderCode;

  /// No description provided for @cfRiderCodeIs.
  ///
  /// In en, this message translates to:
  /// **'Your rider code: {code}. Type it in the BagsakAni Rider app to sign up as the rider of your vehicle.'**
  String cfRiderCodeIs(String code);

  /// No description provided for @cfRiderCodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get a rider code. Try again.'**
  String get cfRiderCodeFailed;

  /// No description provided for @orderDeliveredTapReceived.
  ///
  /// In en, this message translates to:
  /// **'Delivered - tap Received if all is right'**
  String get orderDeliveredTapReceived;

  /// No description provided for @mgTitle.
  ///
  /// In en, this message translates to:
  /// **'Managed by SmartPath'**
  String get mgTitle;

  /// No description provided for @mgOffer.
  ///
  /// In en, this message translates to:
  /// **'Busy on the farm? SmartPath staff can post your products and look after your store for you. You stay in control.'**
  String get mgOffer;

  /// No description provided for @mgSeePlans.
  ///
  /// In en, this message translates to:
  /// **'See the plans'**
  String get mgSeePlans;

  /// No description provided for @mgOnPlan.
  ///
  /// In en, this message translates to:
  /// **'On: {plan}'**
  String mgOnPlan(String plan);

  /// No description provided for @mgManagerIs.
  ///
  /// In en, this message translates to:
  /// **'Your manager: {name}'**
  String mgManagerIs(String name);

  /// No description provided for @mgPausedLine.
  ///
  /// In en, this message translates to:
  /// **'Paused. SmartPath cannot open your store.'**
  String get mgPausedLine;

  /// No description provided for @mgUnpaidLine.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} for this month so SmartPath can start.'**
  String mgUnpaidLine(String amount);

  /// No description provided for @mgWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your OK: {count}'**
  String mgWaitingCount(String count);

  /// No description provided for @mgOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get mgOpen;

  /// No description provided for @mgHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get mgHowTitle;

  /// No description provided for @mgHow1.
  ///
  /// In en, this message translates to:
  /// **'You send photos and a note. SmartPath staff post and update your products for you.'**
  String get mgHow1;

  /// No description provided for @mgHow2.
  ///
  /// In en, this message translates to:
  /// **'Every change shows here with the staff name, the time, and what changed.'**
  String get mgHow2;

  /// No description provided for @mgHow3.
  ///
  /// In en, this message translates to:
  /// **'New products, price changes of more than 20%, promos, and cancelling a paid order wait for your OK.'**
  String get mgHow3;

  /// No description provided for @mgHow4.
  ///
  /// In en, this message translates to:
  /// **'Staff never see your password and never touch your payouts, GCash, or agreement.'**
  String get mgHow4;

  /// No description provided for @mgHow5.
  ///
  /// In en, this message translates to:
  /// **'Pause anytime: staff lose access at once. Stop anytime: the paid month runs to its end.'**
  String get mgHow5;

  /// No description provided for @mgPlanPost.
  ///
  /// In en, this message translates to:
  /// **'Post for me'**
  String get mgPlanPost;

  /// No description provided for @mgPlanPostWhat.
  ///
  /// In en, this message translates to:
  /// **'We post and update your products and stock from your photos, up to {count} changes a month.'**
  String mgPlanPostWhat(String count);

  /// No description provided for @mgPlanRun.
  ///
  /// In en, this message translates to:
  /// **'Run my store'**
  String get mgPlanRun;

  /// No description provided for @mgPlanRunWhat.
  ///
  /// In en, this message translates to:
  /// **'Everything in Post for me, plus buyer messages, orders, deliveries, and a weekly report.'**
  String get mgPlanRunWhat;

  /// No description provided for @mgPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String mgPerMonth(String amount);

  /// No description provided for @mgConsent.
  ///
  /// In en, this message translates to:
  /// **'I let SmartPath staff work on my store as described above. I can pause or stop anytime.'**
  String get mgConsent;

  /// No description provided for @mgStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get mgStart;

  /// No description provided for @mgPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String mgPay(String amount);

  /// No description provided for @mgPaidMonth.
  ///
  /// In en, this message translates to:
  /// **'This month is paid.'**
  String get mgPaidMonth;

  /// No description provided for @mgPause.
  ///
  /// In en, this message translates to:
  /// **'Pause SmartPath'**
  String get mgPause;

  /// No description provided for @mgResume.
  ///
  /// In en, this message translates to:
  /// **'Turn SmartPath back on'**
  String get mgResume;

  /// No description provided for @mgStop.
  ///
  /// In en, this message translates to:
  /// **'Stop at the end of this month'**
  String get mgStop;

  /// No description provided for @mgStopping.
  ///
  /// In en, this message translates to:
  /// **'Stops at the end of this month.'**
  String get mgStopping;

  /// No description provided for @mgSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send to my manager'**
  String get mgSendTitle;

  /// No description provided for @mgSendHelp.
  ///
  /// In en, this message translates to:
  /// **'Take photos of what you want to sell. Write the price, how many you have, and the harvest day.'**
  String get mgSendHelp;

  /// No description provided for @mgSendNote.
  ///
  /// In en, this message translates to:
  /// **'What to post'**
  String get mgSendNote;

  /// No description provided for @mgAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get mgAddPhoto;

  /// No description provided for @mgSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get mgSend;

  /// No description provided for @mgSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. Your manager will post it, and you will see it here.'**
  String get mgSent;

  /// No description provided for @mgWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your OK'**
  String get mgWaitingTitle;

  /// No description provided for @mgApprove.
  ///
  /// In en, this message translates to:
  /// **'OK, do it'**
  String get mgApprove;

  /// No description provided for @mgDecline.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get mgDecline;

  /// No description provided for @mgApproved.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get mgApproved;

  /// No description provided for @mgDeclined.
  ///
  /// In en, this message translates to:
  /// **'Not done.'**
  String get mgDeclined;

  /// No description provided for @mgExpired.
  ///
  /// In en, this message translates to:
  /// **'The product changed since. Nothing was done; your manager will ask again.'**
  String get mgExpired;

  /// No description provided for @mgFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not be done: {reason}'**
  String mgFailed(String reason);

  /// No description provided for @mgDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'What SmartPath did for you'**
  String get mgDoneTitle;

  /// No description provided for @mgDoneBy.
  ///
  /// In en, this message translates to:
  /// **'Done by SmartPath ({name}) for you'**
  String mgDoneBy(String name);

  /// No description provided for @mgYouSaidOk.
  ///
  /// In en, this message translates to:
  /// **'You said OK'**
  String get mgYouSaidOk;

  /// No description provided for @mgNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get mgNothingYet;

  /// No description provided for @mgWhoTitle.
  ///
  /// In en, this message translates to:
  /// **'Who opened your store'**
  String get mgWhoTitle;

  /// No description provided for @mgWhoLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {times} times on {day}'**
  String mgWhoLine(String name, String times, String day);

  /// No description provided for @mgNotOffered.
  ///
  /// In en, this message translates to:
  /// **'Managed by SmartPath is not offered right now.'**
  String get mgNotOffered;

  /// No description provided for @guideForManaged.
  ///
  /// In en, this message translates to:
  /// **'Managed by SmartPath'**
  String get guideForManaged;

  /// No description provided for @guideManagedTitle.
  ///
  /// In en, this message translates to:
  /// **'Let SmartPath look after your store'**
  String get guideManagedTitle;

  /// No description provided for @gMg1.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan. Post for me: we post your products from your photos. Run my store: we also answer buyers and handle orders.'**
  String get gMg1;

  /// No description provided for @gMg2.
  ///
  /// In en, this message translates to:
  /// **'Tick the box, tap Start, then pay for the month. Staff can only open your store after the month is paid.'**
  String get gMg2;

  /// No description provided for @gMg3.
  ///
  /// In en, this message translates to:
  /// **'Send to my manager: take photos and write the price and how many. Your manager posts it for you.'**
  String get gMg3;

  /// No description provided for @gMg4.
  ///
  /// In en, this message translates to:
  /// **'Big changes wait here for your OK. Tap OK, do it, or No.'**
  String get gMg4;

  /// No description provided for @gMg5.
  ///
  /// In en, this message translates to:
  /// **'Everything staff did shows here with their name. Pause SmartPath stops their access at once.'**
  String get gMg5;

  /// No description provided for @adultTermsLead.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you confirm you are 18 or older and agree to the '**
  String get adultTermsLead;

  /// No description provided for @adultTermsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get adultTermsTerms;

  /// No description provided for @adultTermsAnd.
  ///
  /// In en, this message translates to:
  /// **' and the '**
  String get adultTermsAnd;

  /// No description provided for @adultTermsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get adultTermsPrivacy;

  /// No description provided for @adultTermsEnd.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get adultTermsEnd;

  /// No description provided for @orderPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get orderPayNow;

  /// No description provided for @addStepPhotos.
  ///
  /// In en, this message translates to:
  /// **'1. Photos'**
  String get addStepPhotos;

  /// No description provided for @addStepDetails.
  ///
  /// In en, this message translates to:
  /// **'2. What you sell and the price'**
  String get addStepDetails;

  /// No description provided for @addStepWhere.
  ///
  /// In en, this message translates to:
  /// **'3. Where buyers get it'**
  String get addStepWhere;

  /// No description provided for @addStepExtras.
  ///
  /// In en, this message translates to:
  /// **'4. More options (you can skip these)'**
  String get addStepExtras;

  /// No description provided for @pickupPointHelp.
  ///
  /// In en, this message translates to:
  /// **'Where buyers and riders collect your goods: a market stall, store, barangay hall or your farm gate. Choose a public place; don\'t pin your house.'**
  String get pickupPointHelp;

  /// No description provided for @pickupNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your pickup point: buyers see this pin'**
  String get pickupNoticeTitle;

  /// No description provided for @pickupNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a public place like a market stall, store, barangay hall or your farm gate. If you pinned your house, move it.'**
  String get pickupNoticeBody;

  /// No description provided for @pickupNoticeButton.
  ///
  /// In en, this message translates to:
  /// **'Check on the map'**
  String get pickupNoticeButton;

  /// No description provided for @pickupAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup point: {area}'**
  String pickupAreaLabel(String area);

  /// No description provided for @chooseYourOwnPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose your own password'**
  String get chooseYourOwnPassword;

  /// No description provided for @chooseOwnPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'You signed in with a temporary password. Choose your own to continue. The temporary one stops working once you change it.'**
  String get chooseOwnPasswordIntro;

  /// No description provided for @temporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get temporaryPassword;

  /// No description provided for @pleaseEnterTheTemporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter the temporary password'**
  String get pleaseEnterTheTemporaryPassword;

  /// No description provided for @errPasswordChangeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your own password to continue.'**
  String get errPasswordChangeRequired;
  /// No description provided for @clearNotification.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearNotification;

  /// No description provided for @clearAllNotifications.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAllNotifications;

  /// No description provided for @clearAllNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all notifications?'**
  String get clearAllNotificationsTitle;

  /// No description provided for @clearAllNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'They are removed from this list for good. Your orders and messages stay as they are.'**
  String get clearAllNotificationsBody;

  /// No description provided for @notificationsCleared.
  ///
  /// In en, this message translates to:
  /// **'Notifications cleared'**
  String get notificationsCleared;

  /// No description provided for @notificationCleared.
  ///
  /// In en, this message translates to:
  /// **'Notification cleared'**
  String get notificationCleared;

  /// No description provided for @setAPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get setAPassword;

  /// No description provided for @setPasswordGoogleHint.
  ///
  /// In en, this message translates to:
  /// **'You use Google. Add a password to also log in with your email. If you set one before, this replaces it.'**
  String get setPasswordGoogleHint;

  /// No description provided for @vehicleMotorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get vehicleMotorcycle;

  /// No description provided for @vehicleTricycle.
  ///
  /// In en, this message translates to:
  /// **'Tricycle'**
  String get vehicleTricycle;

  /// No description provided for @vehicleMulticab.
  ///
  /// In en, this message translates to:
  /// **'Multicab'**
  String get vehicleMulticab;

  /// No description provided for @vehicleTruck.
  ///
  /// In en, this message translates to:
  /// **'Truck'**
  String get vehicleTruck;

  /// No description provided for @photoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get photoGallery;

  /// No description provided for @scalePhotoReady.
  ///
  /// In en, this message translates to:
  /// **'Scale photo ready ({name})'**
  String scalePhotoReady(String name);

  /// No description provided for @saveScaleWeight.
  ///
  /// In en, this message translates to:
  /// **'Save scale weight'**
  String get saveScaleWeight;

  /// No description provided for @orderPlacedFromOffers.
  ///
  /// In en, this message translates to:
  /// **'Order placed from accepted offers.'**
  String get orderPlacedFromOffers;

  /// No description provided for @acceptFarmerOffers.
  ///
  /// In en, this message translates to:
  /// **'Accept {count} farmer offer(s)'**
  String acceptFarmerOffers(int count);

  /// No description provided for @storesShowWhenOpen.
  ///
  /// In en, this message translates to:
  /// **'Farm stores will show here once farmers open them.'**
  String get storesShowWhenOpen;

}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fil', 'hil'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fil':
      return AppLocalizationsFil();
    case 'hil':
      return AppLocalizationsHil();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
