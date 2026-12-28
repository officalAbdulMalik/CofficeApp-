import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Brewline'**
  String get appTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeBarDark.
  ///
  /// In en, this message translates to:
  /// **'Bar dark'**
  String get themeBarDark;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @commonDecreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get commonDecreaseQuantity;

  /// No description provided for @commonIncreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get commonIncreaseQuantity;

  /// No description provided for @commonQuantityValue.
  ///
  /// In en, this message translates to:
  /// **'Quantity {count}'**
  String commonQuantityValue(int count);

  /// No description provided for @commonStepDone.
  ///
  /// In en, this message translates to:
  /// **'{step}, done'**
  String commonStepDone(String step);

  /// No description provided for @commonStepCurrent.
  ///
  /// In en, this message translates to:
  /// **'{step}, in progress'**
  String commonStepCurrent(String step);

  /// No description provided for @commonStepPending.
  ///
  /// In en, this message translates to:
  /// **'{step}, not started'**
  String commonStepPending(String step);

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get errorGenericMessage;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Sign in again to continue.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that.'**
  String get errorNotFound;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some details need fixing.'**
  String get errorValidation;

  /// No description provided for @errorSlotFull.
  ///
  /// In en, this message translates to:
  /// **'That pickup time just filled up. Pick another time.'**
  String get errorSlotFull;

  /// No description provided for @errorSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Something in your cart just sold out.'**
  String get errorSoldOut;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a few minutes and try again.'**
  String get errorRateLimited;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Try again in a moment.'**
  String get errorServer;

  /// No description provided for @signInBrowseAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Browse as guest'**
  String get signInBrowseAsGuest;

  /// No description provided for @accountLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accountLogOut;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Design system'**
  String get galleryTitle;

  /// No description provided for @gallerySectionColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get gallerySectionColors;

  /// No description provided for @gallerySectionType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get gallerySectionType;

  /// No description provided for @gallerySectionButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get gallerySectionButtons;

  /// No description provided for @gallerySectionCards.
  ///
  /// In en, this message translates to:
  /// **'Cards and rows'**
  String get gallerySectionCards;

  /// No description provided for @gallerySectionPickers.
  ///
  /// In en, this message translates to:
  /// **'Pickers'**
  String get gallerySectionPickers;

  /// No description provided for @gallerySectionProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get gallerySectionProgress;

  /// No description provided for @gallerySectionStates.
  ///
  /// In en, this message translates to:
  /// **'States'**
  String get gallerySectionStates;

  /// No description provided for @gallerySampleHeading.
  ///
  /// In en, this message translates to:
  /// **'What can we make you?'**
  String get gallerySampleHeading;

  /// No description provided for @gallerySampleBody.
  ///
  /// In en, this message translates to:
  /// **'Double espresso with condensed milk. Sweet and creamy.'**
  String get gallerySampleBody;

  /// No description provided for @galleryOrderAgain.
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get galleryOrderAgain;

  /// No description provided for @galleryAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get galleryAddToCart;

  /// No description provided for @galleryLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get galleryLogOut;

  /// No description provided for @galleryLogOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of Brewline?'**
  String get galleryLogOutTitle;

  /// No description provided for @galleryLogOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Your stamps and order history stay saved. Sign in again with your phone number any time.'**
  String get galleryLogOutMessage;

  /// No description provided for @galleryDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get galleryDeleteAccount;

  /// No description provided for @galleryBranchName.
  ///
  /// In en, this message translates to:
  /// **'Ember · Saddar'**
  String get galleryBranchName;

  /// No description provided for @galleryBranchStatus.
  ///
  /// In en, this message translates to:
  /// **'Open · ready in about 6 min'**
  String get galleryBranchStatus;

  /// No description provided for @galleryChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get galleryChange;

  /// No description provided for @galleryYourUsual.
  ///
  /// In en, this message translates to:
  /// **'Your usual'**
  String get galleryYourUsual;

  /// No description provided for @galleryUsualItem.
  ///
  /// In en, this message translates to:
  /// **'Oat Flat White · Large'**
  String get galleryUsualItem;

  /// No description provided for @galleryCoffeePass.
  ///
  /// In en, this message translates to:
  /// **'Coffee Pass'**
  String get galleryCoffeePass;

  /// No description provided for @galleryCoffeePassBody.
  ///
  /// In en, this message translates to:
  /// **'One drink every day for one monthly price. Cancel any time.'**
  String get galleryCoffeePassBody;

  /// No description provided for @galleryPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get galleryPaymentMethods;

  /// No description provided for @galleryPaymentCard.
  ///
  /// In en, this message translates to:
  /// **'Visa ···· 4417'**
  String get galleryPaymentCard;

  /// No description provided for @galleryOrderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Order notifications'**
  String get galleryOrderNotifications;

  /// No description provided for @galleryOrderNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'When your drink is ready'**
  String get galleryOrderNotificationsHint;

  /// No description provided for @gallerySize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get gallerySize;

  /// No description provided for @gallerySizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get gallerySizeSmall;

  /// No description provided for @gallerySizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get gallerySizeMedium;

  /// No description provided for @gallerySizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get gallerySizeLarge;

  /// No description provided for @galleryOunces.
  ///
  /// In en, this message translates to:
  /// **'{oz} oz'**
  String galleryOunces(int oz);

  /// No description provided for @galleryPickupTime.
  ///
  /// In en, this message translates to:
  /// **'Pickup time'**
  String get galleryPickupTime;

  /// No description provided for @gallerySlotAsap.
  ///
  /// In en, this message translates to:
  /// **'ASAP'**
  String get gallerySlotAsap;

  /// No description provided for @gallerySlotFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get gallerySlotFull;

  /// No description provided for @galleryStampsProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of {goal} stamps'**
  String galleryStampsProgress(int count, int goal);

  /// No description provided for @galleryStepReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get galleryStepReceived;

  /// No description provided for @galleryStepMaking.
  ///
  /// In en, this message translates to:
  /// **'Making'**
  String get galleryStepMaking;

  /// No description provided for @galleryStepReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get galleryStepReady;

  /// No description provided for @galleryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get galleryEmptyTitle;

  /// No description provided for @galleryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your past orders will show up here.'**
  String get galleryEmptyMessage;

  /// No description provided for @galleryBrowseMenu.
  ///
  /// In en, this message translates to:
  /// **'Browse the menu'**
  String get galleryBrowseMenu;

  /// No description provided for @signInStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}'**
  String signInStepOf(int step, int count);

  /// No description provided for @signInPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone'**
  String get signInPhoneTitle;

  /// No description provided for @signInPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'We will text you a 4-digit code. No password to remember.'**
  String get signInPhoneBody;

  /// No description provided for @signInPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get signInPhoneLabel;

  /// No description provided for @signInPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'300 1234567'**
  String get signInPhoneHint;

  /// No description provided for @signInPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter your 10-digit mobile number.'**
  String get signInPhoneError;

  /// No description provided for @signInCountryCode.
  ///
  /// In en, this message translates to:
  /// **'+92'**
  String get signInCountryCode;

  /// No description provided for @signInSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get signInSendCode;

  /// No description provided for @signInCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get signInCodeTitle;

  /// No description provided for @signInCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {phone}'**
  String signInCodeSentTo(String phone);

  /// No description provided for @signInCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'4-digit code'**
  String get signInCodeLabel;

  /// No description provided for @signInCodeError.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t match. Try again.'**
  String get signInCodeError;

  /// No description provided for @signInCodeMissing.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it?'**
  String get signInCodeMissing;

  /// No description provided for @signInResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {time}'**
  String signInResendIn(String time);

  /// No description provided for @signInResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get signInResend;

  /// No description provided for @signInVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get signInVerify;

  /// No description provided for @signInProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get signInProfileTitle;

  /// No description provided for @signInProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Your name goes on your cup.'**
  String get signInProfileBody;

  /// No description provided for @signInNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get signInNameLabel;

  /// No description provided for @signInNameHint.
  ///
  /// In en, this message translates to:
  /// **'Sara'**
  String get signInNameHint;

  /// No description provided for @signInBirthdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get signInBirthdayLabel;

  /// No description provided for @signInBirthdayHint.
  ///
  /// In en, this message translates to:
  /// **'Optional · for your free birthday drink'**
  String get signInBirthdayHint;

  /// No description provided for @signInBirthdayPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add your birthday'**
  String get signInBirthdayPlaceholder;

  /// No description provided for @signInStartOrdering.
  ///
  /// In en, this message translates to:
  /// **'Start ordering'**
  String get signInStartOrdering;

  /// No description provided for @signInLegal.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the Terms and Privacy Policy.'**
  String get signInLegal;

  /// No description provided for @onboardingOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order ahead, skip the line'**
  String get onboardingOrderTitle;

  /// No description provided for @onboardingOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Choose your drink on the app. It is made before you arrive.'**
  String get onboardingOrderBody;

  /// No description provided for @onboardingPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up when it suits you'**
  String get onboardingPickupTitle;

  /// No description provided for @onboardingPickupBody.
  ///
  /// In en, this message translates to:
  /// **'Choose ASAP or a time. We tell you the moment it is ready.'**
  String get onboardingPickupBody;

  /// No description provided for @onboardingRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Every 10th drink is free'**
  String get onboardingRewardsTitle;

  /// No description provided for @onboardingRewardsBody.
  ///
  /// In en, this message translates to:
  /// **'Each drink earns a stamp. Rewards are added to your account automatically.'**
  String get onboardingRewardsBody;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String onboardingPageOf(int page, int count);

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get cartTitle;

  /// No description provided for @cartRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cartRemove;

  /// No description provided for @cartPickupAtBranch.
  ///
  /// In en, this message translates to:
  /// **'Pickup at {branch}'**
  String cartPickupAtBranch(String branch);

  /// No description provided for @cartPickupAsap.
  ///
  /// In en, this message translates to:
  /// **'As soon as possible · ~{minutes} min'**
  String cartPickupAsap(int minutes);

  /// No description provided for @cartPickupAt.
  ///
  /// In en, this message translates to:
  /// **'At {time}'**
  String cartPickupAt(String time);

  /// No description provided for @cartChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get cartChange;

  /// No description provided for @cartDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cartDone;

  /// No description provided for @cartSlotAsap.
  ///
  /// In en, this message translates to:
  /// **'ASAP'**
  String get cartSlotAsap;

  /// No description provided for @cartSlotFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get cartSlotFull;

  /// No description provided for @cartSlotsHint.
  ///
  /// In en, this message translates to:
  /// **'Greyed times are full. We only offer times the bar can make.'**
  String get cartSlotsHint;

  /// No description provided for @cartSlotsError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load pickup times. ASAP still works.'**
  String get cartSlotsError;

  /// No description provided for @cartBusyNote.
  ///
  /// In en, this message translates to:
  /// **'The bar is busy, so pickup is about 10 minutes later.'**
  String get cartBusyNote;

  /// No description provided for @cartPausedMessage.
  ///
  /// In en, this message translates to:
  /// **'App ordering is paused for a moment. Order at the counter, or try again soon.'**
  String get cartPausedMessage;

  /// No description provided for @cartSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cartSubtotal;

  /// No description provided for @cartTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get cartTax;

  /// No description provided for @cartTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get cartTotal;

  /// No description provided for @cartStampsToEarn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You will earn 1 stamp} other{You will earn {count} stamps}}'**
  String cartStampsToEarn(int count);

  /// No description provided for @cartPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String cartPay(String amount);

  /// No description provided for @cartSignInToOrder.
  ///
  /// In en, this message translates to:
  /// **'Sign in to order'**
  String get cartSignInToOrder;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a drink and it will show up here.'**
  String get cartEmptyMessage;

  /// No description provided for @cartBrowseMenu.
  ///
  /// In en, this message translates to:
  /// **'Browse the menu'**
  String get cartBrowseMenu;

  /// No description provided for @menuSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search drinks and food'**
  String get menuSearchHint;

  /// No description provided for @menuSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get menuSearchClear;

  /// No description provided for @menuSoldOutToday.
  ///
  /// In en, this message translates to:
  /// **'Sold out today'**
  String get menuSoldOutToday;

  /// No description provided for @menuViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart · {count, plural, =1{1 item} other{{count} items}}'**
  String menuViewCart(int count);

  /// No description provided for @menuNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches that'**
  String get menuNoResults;

  /// No description provided for @menuNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try another word, like latte or croissant.'**
  String get menuNoResultsHint;

  /// No description provided for @customizeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get customizeFree;

  /// No description provided for @customizePriceDelta.
  ///
  /// In en, this message translates to:
  /// **'+{price}'**
  String customizePriceDelta(String price);

  /// No description provided for @customizeExtras.
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get customizeExtras;

  /// No description provided for @customizeExtrasHint.
  ///
  /// In en, this message translates to:
  /// **'Shots, syrup, sweetness · optional'**
  String get customizeExtrasHint;

  /// No description provided for @customizeExtrasAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get customizeExtrasAdd;

  /// No description provided for @customizeExtrasEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get customizeExtrasEdit;

  /// No description provided for @customizeExtrasSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add extras'**
  String get customizeExtrasSheetTitle;

  /// No description provided for @customizeExtrasLimit.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {max}.'**
  String customizeExtrasLimit(int max);

  /// No description provided for @customizeExtrasDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get customizeExtrasDone;

  /// No description provided for @customizeAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get customizeAddToCart;

  /// No description provided for @customizeAdded.
  ///
  /// In en, this message translates to:
  /// **'{item} added to your cart'**
  String customizeAdded(String item);

  /// No description provided for @customizeViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get customizeViewCart;

  /// No description provided for @customizeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer on the menu.'**
  String get customizeNotFound;

  /// No description provided for @ordersActiveTab.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String ordersActiveTab(int count);

  /// No description provided for @ordersPastTab.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get ordersPastTab;

  /// No description provided for @ordersToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ordersToday;

  /// No description provided for @ordersYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get ordersYesterday;

  /// No description provided for @ordersReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get ordersReorder;

  /// No description provided for @ordersReorderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Those items aren\'t available right now.'**
  String get ordersReorderUnavailable;

  /// No description provided for @ordersPickedUp.
  ///
  /// In en, this message translates to:
  /// **'picked up'**
  String get ordersPickedUp;

  /// No description provided for @ordersFreeReward.
  ///
  /// In en, this message translates to:
  /// **'free reward'**
  String get ordersFreeReward;

  /// No description provided for @ordersCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersCancelled;

  /// No description provided for @ordersGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your orders'**
  String get ordersGuestTitle;

  /// No description provided for @ordersGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Your active and past orders show up here once you sign in.'**
  String get ordersGuestMessage;

  /// No description provided for @ordersSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get ordersSignIn;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersNoActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the way'**
  String get ordersNoActiveTitle;

  /// No description provided for @ordersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your orders will show up here.'**
  String get ordersEmptyMessage;

  /// No description provided for @orderStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get orderStatusReceived;

  /// No description provided for @orderStatusMaking.
  ///
  /// In en, this message translates to:
  /// **'Making'**
  String get orderStatusMaking;

  /// No description provided for @orderStepReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get orderStepReady;

  /// No description provided for @orderStatusReadyShelf.
  ///
  /// In en, this message translates to:
  /// **'ready on shelf {shelf}'**
  String orderStatusReadyShelf(String shelf);

  /// No description provided for @orderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order {code}'**
  String orderTitle(String code);

  /// No description provided for @orderNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this order.'**
  String get orderNotFound;

  /// No description provided for @orderReadyAt.
  ///
  /// In en, this message translates to:
  /// **'Ready at about {time}'**
  String orderReadyAt(String time);

  /// No description provided for @orderReadyNow.
  ///
  /// In en, this message translates to:
  /// **'Ready now'**
  String get orderReadyNow;

  /// No description provided for @orderReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'We got your order'**
  String get orderReceivedTitle;

  /// No description provided for @orderReceivedBody.
  ///
  /// In en, this message translates to:
  /// **'The bar will start it in a moment. This page tells you when it is on the shelf.'**
  String get orderReceivedBody;

  /// No description provided for @orderMakingTitle.
  ///
  /// In en, this message translates to:
  /// **'Making your drinks'**
  String get orderMakingTitle;

  /// No description provided for @orderMakingBody.
  ///
  /// In en, this message translates to:
  /// **'This page tells you when it is on the shelf. Skip the queue and go straight to pickup.'**
  String get orderMakingBody;

  /// No description provided for @orderReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your order is ready'**
  String get orderReadyTitle;

  /// No description provided for @orderReadyBody.
  ///
  /// In en, this message translates to:
  /// **'It is waiting on shelf {shelf}. Skip the queue and grab it.'**
  String orderReadyBody(String shelf);

  /// No description provided for @orderPickedUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your drinks'**
  String get orderPickedUpTitle;

  /// No description provided for @orderPickedUpBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for ordering with us. Your stamps are on their way.'**
  String get orderPickedUpBody;

  /// No description provided for @orderPickedUpBodyNoStamps.
  ///
  /// In en, this message translates to:
  /// **'Thanks for ordering with us.'**
  String get orderPickedUpBodyNoStamps;

  /// No description provided for @orderCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelledTitle;

  /// No description provided for @orderCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled. You have not been charged.'**
  String get orderCancelledBody;

  /// No description provided for @orderPickupShelf.
  ///
  /// In en, this message translates to:
  /// **'Pickup shelf'**
  String get orderPickupShelf;

  /// No description provided for @orderShelfPending.
  ///
  /// In en, this message translates to:
  /// **'When ready'**
  String get orderShelfPending;

  /// No description provided for @orderNameOnCup.
  ///
  /// In en, this message translates to:
  /// **'Name on cup'**
  String get orderNameOnCup;

  /// No description provided for @orderViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View order details'**
  String get orderViewDetails;

  /// No description provided for @orderRunningLate.
  ///
  /// In en, this message translates to:
  /// **'I\'m running late'**
  String get orderRunningLate;

  /// No description provided for @orderLateConfirmed.
  ///
  /// In en, this message translates to:
  /// **'We told the bar. Pickup moved to {time}.'**
  String orderLateConfirmed(String time);

  /// No description provided for @orderBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get orderBranch;

  /// No description provided for @orderPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get orderPayment;

  /// No description provided for @orderStampsEarned.
  ///
  /// In en, this message translates to:
  /// **'Stamps earned'**
  String get orderStampsEarned;

  /// No description provided for @orderStampsValue.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String orderStampsValue(int count);

  /// No description provided for @orderGetReceipt.
  ///
  /// In en, this message translates to:
  /// **'Get receipt'**
  String get orderGetReceipt;

  /// No description provided for @orderReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get orderReportProblem;

  /// No description provided for @orderAgain.
  ///
  /// In en, this message translates to:
  /// **'Order this again'**
  String get orderAgain;

  /// No description provided for @orderPickedUpAt.
  ///
  /// In en, this message translates to:
  /// **'Picked up {day} at {time}'**
  String orderPickedUpAt(String day, String time);

  /// No description provided for @orderInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get orderInProgress;

  /// No description provided for @accountGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re browsing as a guest'**
  String get accountGuestTitle;

  /// No description provided for @accountGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your usual, collect stamps and see your orders.'**
  String get accountGuestMessage;

  /// No description provided for @accountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get accountEdit;

  /// No description provided for @accountRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get accountRewards;

  /// No description provided for @accountRewardsSummary.
  ///
  /// In en, this message translates to:
  /// **'{stamps, plural, =1{1 stamp} other{{stamps} stamps}} · {rewards, plural, =0{no rewards yet} =1{1 reward ready} other{{rewards} rewards ready}}'**
  String accountRewardsSummary(int stamps, int rewards);

  /// No description provided for @accountPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'How you pay'**
  String get accountPaymentMethods;

  /// No description provided for @accountFavouriteBranch.
  ///
  /// In en, this message translates to:
  /// **'Favourite branch'**
  String get accountFavouriteBranch;

  /// No description provided for @accountOrderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Order notifications'**
  String get accountOrderNotifications;

  /// No description provided for @accountOrderNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'When your drink is ready'**
  String get accountOrderNotificationsHint;

  /// No description provided for @accountHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get accountHelp;

  /// No description provided for @accountPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & terms'**
  String get accountPrivacy;

  /// No description provided for @accountLogOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of Brewline?'**
  String get accountLogOutTitle;

  /// No description provided for @accountLogOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Your stamps and order history stay saved. Sign in again with your phone number any time.'**
  String get accountLogOutMessage;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. When you delete your account you lose:'**
  String get deleteBody;

  /// No description provided for @deleteLoseStamps.
  ///
  /// In en, this message translates to:
  /// **'{stamps, plural, =1{1 stamp} other{{stamps} stamps}} and {rewards, plural, =0{your progress to a free drink} =1{1 reward ready to use} other{{rewards} rewards ready to use}}'**
  String deleteLoseStamps(int stamps, int rewards);

  /// No description provided for @deleteLoseHistory.
  ///
  /// In en, this message translates to:
  /// **'Your order history and saved usual'**
  String get deleteLoseHistory;

  /// No description provided for @deleteLoseCards.
  ///
  /// In en, this message translates to:
  /// **'Your name, phone number and birthday'**
  String get deleteLoseCards;

  /// No description provided for @deletePurgeNote.
  ///
  /// In en, this message translates to:
  /// **'We delete your personal data within 30 days. Receipts we must keep for tax are stored without your name.'**
  String get deletePurgeNote;

  /// No description provided for @deleteConfirmCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I understand my stamps and rewards will be lost.'**
  String get deleteConfirmCheckbox;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteConfirm;

  /// No description provided for @deleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get deleteKeep;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'What can we make you?'**
  String get homeTitle;

  /// No description provided for @homeBranchOpen.
  ///
  /// In en, this message translates to:
  /// **'Open · ready in about {minutes} min'**
  String homeBranchOpen(int minutes);

  /// No description provided for @homeBranchPaused.
  ///
  /// In en, this message translates to:
  /// **'App orders paused · order at the counter'**
  String get homeBranchPaused;

  /// No description provided for @homePickBranch.
  ///
  /// In en, this message translates to:
  /// **'Pick a branch'**
  String get homePickBranch;

  /// No description provided for @homeYourUsual.
  ///
  /// In en, this message translates to:
  /// **'Your usual'**
  String get homeYourUsual;

  /// No description provided for @homeUsualMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String homeUsualMore(int count);

  /// No description provided for @homeOrderAgain.
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get homeOrderAgain;

  /// No description provided for @homeStampsProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of {goal} stamps'**
  String homeStampsProgress(int count, int goal);

  /// No description provided for @homeSeeRewards.
  ///
  /// In en, this message translates to:
  /// **'See rewards'**
  String get homeSeeRewards;

  /// No description provided for @homeStampsToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Your free drink is ready} =1{1 more drink until a free one} other{{count} more drinks until a free one}}'**
  String homeStampsToGo(int count);

  /// No description provided for @homeGuestStamps.
  ///
  /// In en, this message translates to:
  /// **'Sign in to collect stamps. Every 10th drink is free.'**
  String get homeGuestStamps;

  /// No description provided for @homePopular.
  ///
  /// In en, this message translates to:
  /// **'Popular today'**
  String get homePopular;

  /// No description provided for @homeFullMenu.
  ///
  /// In en, this message translates to:
  /// **'Full menu'**
  String get homeFullMenu;

  /// No description provided for @homeAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add {item}'**
  String homeAddItem(String item);

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'{period, select, morning{Good morning, {name}} afternoon{Good afternoon, {name}} other{Good evening, {name}}}'**
  String homeGreeting(String period, String name);

  /// No description provided for @homeGreetingGuest.
  ///
  /// In en, this message translates to:
  /// **'{period, select, morning{Good morning} afternoon{Good afternoon} other{Good evening}}'**
  String homeGreetingGuest(String period);

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTitle;

  /// No description provided for @rewardsStamps.
  ///
  /// In en, this message translates to:
  /// **'stamps'**
  String get rewardsStamps;

  /// No description provided for @rewardsNextFree.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Your free drink is ready to use.} =1{1 more drink and your next one is free.} other{{count} more drinks and your next one is free.}}'**
  String rewardsNextFree(int count);

  /// No description provided for @rewardsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to use'**
  String get rewardsReady;

  /// No description provided for @rewardsUseBefore.
  ///
  /// In en, this message translates to:
  /// **'{detail} · use it at checkout before {date}'**
  String rewardsUseBefore(String detail, String date);

  /// No description provided for @rewardsCoffeePass.
  ///
  /// In en, this message translates to:
  /// **'Coffee Pass'**
  String get rewardsCoffeePass;

  /// No description provided for @rewardsCoffeePassBody.
  ///
  /// In en, this message translates to:
  /// **'One drink every day for one monthly price. Cancel any time.'**
  String get rewardsCoffeePassBody;

  /// No description provided for @rewardsHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get rewardsHowItWorks;

  /// No description provided for @rewardsHowStamps.
  ///
  /// In en, this message translates to:
  /// **'1 stamp for every drink · {goal} stamps = 1 free drink'**
  String rewardsHowStamps(int goal);

  /// No description provided for @rewardsHowInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend: you both get 2 stamps after their first paid order'**
  String get rewardsHowInvite;

  /// No description provided for @posTitle.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get posTitle;

  /// No description provided for @posSignedIn.
  ///
  /// In en, this message translates to:
  /// **'{name} · on shift'**
  String posSignedIn(String name);

  /// No description provided for @posDayClose.
  ///
  /// In en, this message translates to:
  /// **'Day close'**
  String get posDayClose;

  /// No description provided for @posSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search menu'**
  String get posSearchHint;

  /// No description provided for @posBarWait.
  ///
  /// In en, this message translates to:
  /// **'Bar wait ~{minutes} min'**
  String posBarWait(int minutes);

  /// No description provided for @posSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get posSoldOut;

  /// No description provided for @posTopSeller.
  ///
  /// In en, this message translates to:
  /// **'Top seller'**
  String get posTopSeller;

  /// No description provided for @posNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get posNewOrder;

  /// No description provided for @posEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap an item to start an order'**
  String get posEmptyTitle;

  /// No description provided for @posLoyaltyHint.
  ///
  /// In en, this message translates to:
  /// **'Customer phone for stamps'**
  String get posLoyaltyHint;

  /// No description provided for @posLoyaltyFind.
  ///
  /// In en, this message translates to:
  /// **'Find customer'**
  String get posLoyaltyFind;

  /// No description provided for @posLoyaltyMissed.
  ///
  /// In en, this message translates to:
  /// **'No member with that number.'**
  String get posLoyaltyMissed;

  /// No description provided for @posMemberStamps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stamp} other{{count} stamps}}'**
  String posMemberStamps(int count);

  /// No description provided for @posMemberNextFree.
  ///
  /// In en, this message translates to:
  /// **'{count} stamps · next drink free'**
  String posMemberNextFree(int count);

  /// No description provided for @posRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove customer'**
  String get posRemoveMember;

  /// No description provided for @posTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip for the team'**
  String get posTipTitle;

  /// No description provided for @posTipNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get posTipNone;

  /// No description provided for @posTipPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String posTipPercent(int percent);

  /// No description provided for @posTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get posTip;

  /// No description provided for @posPayCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get posPayCard;

  /// No description provided for @posPayCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get posPayCash;

  /// No description provided for @posPayQr.
  ///
  /// In en, this message translates to:
  /// **'QR pay'**
  String get posPayQr;

  /// No description provided for @posPayHint.
  ///
  /// In en, this message translates to:
  /// **'Sends to the bar queue.'**
  String get posPayHint;

  /// No description provided for @posWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get posWalkIn;

  /// No description provided for @posSent.
  ///
  /// In en, this message translates to:
  /// **'Order {code} sent to the bar'**
  String posSent(String code);

  /// No description provided for @queueTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get queueTitle;

  /// No description provided for @queueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{branch} · {barista} on bar · wait about {minutes} min'**
  String queueSubtitle(String branch, String barista, int minutes);

  /// No description provided for @queueAppOrders.
  ///
  /// In en, this message translates to:
  /// **'App orders'**
  String get queueAppOrders;

  /// No description provided for @queueModeOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get queueModeOn;

  /// No description provided for @queueModeBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get queueModeBusy;

  /// No description provided for @queueModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get queueModeOff;

  /// No description provided for @queueModeOnNote.
  ///
  /// In en, this message translates to:
  /// **'New app orders come in normally.'**
  String get queueModeOnNote;

  /// No description provided for @queueModeBusyNote.
  ///
  /// In en, this message translates to:
  /// **'New app orders get 10 extra minutes.'**
  String get queueModeBusyNote;

  /// No description provided for @queueModeOffNote.
  ///
  /// In en, this message translates to:
  /// **'App ordering is paused. The counter still works.'**
  String get queueModeOffNote;

  /// No description provided for @queueColumnNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get queueColumnNew;

  /// No description provided for @queueColumnMaking.
  ///
  /// In en, this message translates to:
  /// **'Making'**
  String get queueColumnMaking;

  /// No description provided for @queueColumnReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get queueColumnReady;

  /// No description provided for @queueStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get queueStart;

  /// No description provided for @queueReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get queueReady;

  /// No description provided for @queuePickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get queuePickedUp;

  /// No description provided for @queueShelf.
  ///
  /// In en, this message translates to:
  /// **'Shelf {shelf}'**
  String queueShelf(String shelf);

  /// No description provided for @queueChannelApp.
  ///
  /// In en, this message translates to:
  /// **'App · {time}'**
  String queueChannelApp(String time);

  /// No description provided for @queueChannelWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get queueChannelWeb;

  /// No description provided for @queueChannelCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get queueChannelCounter;

  /// No description provided for @queueChannelTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get queueChannelTable;

  /// No description provided for @queueJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get queueJustNow;

  /// No description provided for @queueMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String queueMinutes(int minutes);

  /// No description provided for @queueWaitingMinutes.
  ///
  /// In en, this message translates to:
  /// **'waiting {minutes} min'**
  String queueWaitingMinutes(int minutes);

  /// No description provided for @queueSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out:'**
  String get queueSoldOut;

  /// No description provided for @queueMarkSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Mark item sold out'**
  String get queueMarkSoldOut;

  /// No description provided for @queueMarkSoldOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark an item sold out'**
  String get queueMarkSoldOutTitle;

  /// No description provided for @queueBackInStock.
  ///
  /// In en, this message translates to:
  /// **'Mark {item} back in stock'**
  String queueBackInStock(String item);

  /// No description provided for @queueOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get queueOnline;

  /// No description provided for @staffOpenPos.
  ///
  /// In en, this message translates to:
  /// **'Counter POS'**
  String get staffOpenPos;

  /// No description provided for @staffOpenQueue.
  ///
  /// In en, this message translates to:
  /// **'Bar queue'**
  String get staffOpenQueue;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// No description provided for @commonLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open that page.'**
  String get commonLinkFailed;

  /// No description provided for @errorBranchClosed.
  ///
  /// In en, this message translates to:
  /// **'This branch is closed right now. Pick another branch or come back when it opens.'**
  String get errorBranchClosed;

  /// No description provided for @errorTooManyOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'Pick up your open orders before placing another one.'**
  String get errorTooManyOpenOrders;

  /// No description provided for @errorRewardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That reward was already used or has expired.'**
  String get errorRewardUnavailable;

  /// No description provided for @errorPaymentRequired.
  ///
  /// In en, this message translates to:
  /// **'Take payment before handing this over.'**
  String get errorPaymentRequired;

  /// No description provided for @errorManagerPin.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a manager\'s PIN.'**
  String get errorManagerPin;

  /// No description provided for @errorAlreadyClocked.
  ///
  /// In en, this message translates to:
  /// **'That person is already clocked in or out.'**
  String get errorAlreadyClocked;

  /// No description provided for @errorOpenOrder.
  ///
  /// In en, this message translates to:
  /// **'You have an order on the way. Pick it up first, then delete your account.'**
  String get errorOpenOrder;

  /// No description provided for @errorBadStatus.
  ///
  /// In en, this message translates to:
  /// **'This order already moved on. Check its status.'**
  String get errorBadStatus;

  /// No description provided for @errorTooLate.
  ///
  /// In en, this message translates to:
  /// **'We can hold an order for up to 30 minutes.'**
  String get errorTooLate;

  /// No description provided for @signInStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Team members: enter your 4-digit PIN instead.'**
  String get signInStaffHint;

  /// No description provided for @signInInviteLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get signInInviteLabel;

  /// No description provided for @signInInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional · from a friend, you both get 2 stamps'**
  String get signInInviteHint;

  /// No description provided for @signInInvitePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'ABC123'**
  String get signInInvitePlaceholder;

  /// No description provided for @signInInviteError.
  ///
  /// In en, this message translates to:
  /// **'That invite code isn\'t right.'**
  String get signInInviteError;

  /// No description provided for @signInNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get signInNameError;

  /// No description provided for @signInRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a while, then ask for a new code.'**
  String get signInRateLimited;

  /// No description provided for @homeBranchClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed right now'**
  String get homeBranchClosed;

  /// No description provided for @homeInbox.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get homeInbox;

  /// No description provided for @homeInboxUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Messages, 1 new} other{Messages, {count} new}}'**
  String homeInboxUnread(int count);

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get inboxTitle;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'We tell you here when your order is ready or a reward is waiting.'**
  String get inboxEmptyMessage;

  /// No description provided for @cartPayAtPickup.
  ///
  /// In en, this message translates to:
  /// **'Pay when you pick up'**
  String get cartPayAtPickup;

  /// No description provided for @cartPayAtPickupHint.
  ///
  /// In en, this message translates to:
  /// **'Cash, card or QR at the counter'**
  String get cartPayAtPickupHint;

  /// No description provided for @cartPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order · {amount}'**
  String cartPlaceOrder(String amount);

  /// No description provided for @cartUseReward.
  ///
  /// In en, this message translates to:
  /// **'Use your free drink'**
  String get cartUseReward;

  /// No description provided for @cartRewardDiscount.
  ///
  /// In en, this message translates to:
  /// **'Free drink'**
  String get cartRewardDiscount;

  /// No description provided for @cartSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out. Remove it to continue.'**
  String get cartSoldOut;

  /// No description provided for @cartQtyOf.
  ///
  /// In en, this message translates to:
  /// **'{item}, quantity {count}'**
  String cartQtyOf(String item, int count);

  /// No description provided for @orderDiscount.
  ///
  /// In en, this message translates to:
  /// **'Free drink'**
  String get orderDiscount;

  /// No description provided for @orderTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get orderTip;

  /// No description provided for @orderTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get orderTax;

  /// No description provided for @orderPayAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Pay at the counter'**
  String get orderPayAtCounter;

  /// No description provided for @orderToPay.
  ///
  /// In en, this message translates to:
  /// **'{amount} to pay at the counter'**
  String orderToPay(String amount);

  /// No description provided for @orderPaidCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get orderPaidCash;

  /// No description provided for @orderPaidCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get orderPaidCard;

  /// No description provided for @orderPaidQr.
  ///
  /// In en, this message translates to:
  /// **'QR pay'**
  String get orderPaidQr;

  /// No description provided for @orderPaidReward.
  ///
  /// In en, this message translates to:
  /// **'Free drink'**
  String get orderPaidReward;

  /// No description provided for @orderRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get orderRefunded;

  /// No description provided for @orderNotCharged.
  ///
  /// In en, this message translates to:
  /// **'Not charged'**
  String get orderNotCharged;

  /// No description provided for @orderCancelledRefunded.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled and your payment was refunded.'**
  String get orderCancelledRefunded;

  /// No description provided for @orderCancelledReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String orderCancelledReason(String reason);

  /// No description provided for @orderReadyBodyNoShelf.
  ///
  /// In en, this message translates to:
  /// **'Ask for it at the bar. Skip the queue and grab it.'**
  String get orderReadyBodyNoShelf;

  /// No description provided for @ordersLoadOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older orders'**
  String get ordersLoadOlder;

  /// No description provided for @orderStatusReady.
  ///
  /// In en, this message translates to:
  /// **'ready'**
  String get orderStatusReady;

  /// No description provided for @accountPayAtPickup.
  ///
  /// In en, this message translates to:
  /// **'At the counter, when you pick up'**
  String get accountPayAtPickup;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get editProfileTitle;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpTitle;

  /// No description provided for @helpCall.
  ///
  /// In en, this message translates to:
  /// **'Call {branch}'**
  String helpCall(String branch);

  /// No description provided for @helpDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions to {branch}'**
  String helpDirections(String branch);

  /// No description provided for @helpMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Send us a message'**
  String get helpMessageLabel;

  /// No description provided for @helpMessageAbout.
  ///
  /// In en, this message translates to:
  /// **'About order {code}'**
  String helpMessageAbout(String code);

  /// No description provided for @helpMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened'**
  String get helpMessageHint;

  /// No description provided for @helpSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get helpSend;

  /// No description provided for @helpSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. The café has your message.'**
  String get helpSent;

  /// No description provided for @rewardsInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your invite code'**
  String get rewardsInviteTitle;

  /// No description provided for @rewardsInviteCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy invite code'**
  String get rewardsInviteCopy;

  /// No description provided for @rewardsInviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get rewardsInviteCopied;

  /// No description provided for @rewardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rewards yet. Keep collecting stamps.'**
  String get rewardsEmpty;

  /// No description provided for @menuEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The menu is being updated'**
  String get menuEmptyTitle;

  /// No description provided for @menuEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Check back in a little while.'**
  String get menuEmptyMessage;

  /// No description provided for @posEditLine.
  ///
  /// In en, this message translates to:
  /// **'Edit {item}'**
  String posEditLine(String item);

  /// No description provided for @posRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove from order'**
  String get posRemoveLine;

  /// No description provided for @posLineSave.
  ///
  /// In en, this message translates to:
  /// **'Update order'**
  String get posLineSave;

  /// No description provided for @posDetails.
  ///
  /// In en, this message translates to:
  /// **'{name} · {place}'**
  String posDetails(String name, String place);

  /// No description provided for @posTakeaway.
  ///
  /// In en, this message translates to:
  /// **'Takeaway'**
  String get posTakeaway;

  /// No description provided for @posDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Name and table'**
  String get posDetailsTitle;

  /// No description provided for @posNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name on cup'**
  String get posNameLabel;

  /// No description provided for @posTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get posTableLabel;

  /// No description provided for @posTableNumber.
  ///
  /// In en, this message translates to:
  /// **'Table {number}'**
  String posTableNumber(String number);

  /// No description provided for @posTableHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for takeaway'**
  String get posTableHint;

  /// No description provided for @posUseReward.
  ///
  /// In en, this message translates to:
  /// **'Use free drink'**
  String get posUseReward;

  /// No description provided for @posClearOrder.
  ///
  /// In en, this message translates to:
  /// **'Clear order'**
  String get posClearOrder;

  /// No description provided for @posFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent. {reason} Tap pay again; it will never be sent twice.'**
  String posFailed(String reason);

  /// No description provided for @queueOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline · showing the last tickets we got'**
  String get queueOffline;

  /// No description provided for @queueTakePayment.
  ///
  /// In en, this message translates to:
  /// **'Take {amount}'**
  String queueTakePayment(String amount);

  /// No description provided for @queueTakePaymentBody.
  ///
  /// In en, this message translates to:
  /// **'Order {code} is not paid yet. How did they pay?'**
  String queueTakePaymentBody(String code);

  /// No description provided for @queueToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay {amount}'**
  String queueToPay(String amount);

  /// No description provided for @queuePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get queuePaid;

  /// No description provided for @queueLate.
  ///
  /// In en, this message translates to:
  /// **'Running {minutes} min late'**
  String queueLate(int minutes);

  /// No description provided for @queueCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get queueCancel;

  /// No description provided for @queueCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel order {code}?'**
  String queueCancelTitle(String code);

  /// No description provided for @queueCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get queueCancelReason;

  /// No description provided for @queueCancelReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Shown to the customer'**
  String get queueCancelReasonHint;

  /// No description provided for @queueManagerPin.
  ///
  /// In en, this message translates to:
  /// **'Manager PIN'**
  String get queueManagerPin;

  /// No description provided for @queueManagerPinHint.
  ///
  /// In en, this message translates to:
  /// **'Needed to refund a paid order'**
  String get queueManagerPinHint;

  /// No description provided for @queueCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get queueCancelConfirm;

  /// No description provided for @queueCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get queueCancelKeep;

  /// No description provided for @queueCancelRefund.
  ///
  /// In en, this message translates to:
  /// **'They paid {amount}. Give it back before you confirm.'**
  String queueCancelRefund(String amount);

  /// No description provided for @queueSwitchBranch.
  ///
  /// In en, this message translates to:
  /// **'Switch branch'**
  String get queueSwitchBranch;

  /// No description provided for @queueColumnEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get queueColumnEmpty;

  /// No description provided for @queueLogOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of this tablet?'**
  String get queueLogOutTitle;

  /// No description provided for @queueLogOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You need your phone number and PIN to sign in again.'**
  String get queueLogOutMessage;

  /// No description provided for @queueTicketTime.
  ///
  /// In en, this message translates to:
  /// **'Order {code}'**
  String queueTicketTime(String code);

  /// No description provided for @clockTitle.
  ///
  /// In en, this message translates to:
  /// **'Clock in or out'**
  String get clockTitle;

  /// No description provided for @clockOpen.
  ///
  /// In en, this message translates to:
  /// **'Clock in or out'**
  String get clockOpen;

  /// No description provided for @clockPin.
  ///
  /// In en, this message translates to:
  /// **'Your PIN'**
  String get clockPin;

  /// No description provided for @clockPinHint.
  ///
  /// In en, this message translates to:
  /// **'4 digits'**
  String get clockPinHint;

  /// No description provided for @clockIn.
  ///
  /// In en, this message translates to:
  /// **'Clock in'**
  String get clockIn;

  /// No description provided for @clockOut.
  ///
  /// In en, this message translates to:
  /// **'Clock out'**
  String get clockOut;

  /// No description provided for @clockPinError.
  ///
  /// In en, this message translates to:
  /// **'No one here has that PIN.'**
  String get clockPinError;

  /// No description provided for @clockedIn.
  ///
  /// In en, this message translates to:
  /// **'{name} clocked in at {time}'**
  String clockedIn(String name, String time);

  /// No description provided for @clockedOut.
  ///
  /// In en, this message translates to:
  /// **'{name} clocked out at {time}'**
  String clockedOut(String name, String time);

  /// No description provided for @shiftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your next shifts'**
  String get shiftsTitle;

  /// No description provided for @shiftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shifts published yet.'**
  String get shiftsEmpty;

  /// No description provided for @shiftTime.
  ///
  /// In en, this message translates to:
  /// **'{day} · {starts} to {ends}'**
  String shiftTime(String day, String starts, String ends);

  /// No description provided for @dayTitle.
  ///
  /// In en, this message translates to:
  /// **'Day close'**
  String get dayTitle;

  /// No description provided for @dayOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get dayOrders;

  /// No description provided for @daySales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get daySales;

  /// No description provided for @dayTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get dayTips;

  /// No description provided for @dayRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get dayRefunds;

  /// No description provided for @dayCash.
  ///
  /// In en, this message translates to:
  /// **'Cash in the drawer'**
  String get dayCash;

  /// No description provided for @dayCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get dayCard;

  /// No description provided for @dayQr.
  ///
  /// In en, this message translates to:
  /// **'QR pay'**
  String get dayQr;

  /// No description provided for @dayOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish or cancel 1 open order first.} other{Finish or cancel {count} open orders first.}}'**
  String dayOpenOrders(int count);

  /// No description provided for @dayCounted.
  ///
  /// In en, this message translates to:
  /// **'Cash counted'**
  String get dayCounted;

  /// No description provided for @dayCountedHint.
  ///
  /// In en, this message translates to:
  /// **'Count the drawer, without the float'**
  String get dayCountedHint;

  /// No description provided for @dayNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get dayNote;

  /// No description provided for @dayNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional · why the count differs'**
  String get dayNoteHint;

  /// No description provided for @dayDifferenceNone.
  ///
  /// In en, this message translates to:
  /// **'The drawer matches.'**
  String get dayDifferenceNone;

  /// No description provided for @dayDifferenceOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than expected'**
  String dayDifferenceOver(String amount);

  /// No description provided for @dayDifferenceShort.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than expected'**
  String dayDifferenceShort(String amount);

  /// No description provided for @dayClose.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get dayClose;

  /// No description provided for @dayConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the day?'**
  String get dayConfirmTitle;

  /// No description provided for @dayConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Today’s totals are saved for the owner and can’t be changed afterwards.'**
  String get dayConfirmMessage;

  /// No description provided for @dayClosed.
  ///
  /// In en, this message translates to:
  /// **'Today is closed. Counted cash: {amount}.'**
  String dayClosed(String amount);

  /// No description provided for @dayAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get dayAmountError;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
