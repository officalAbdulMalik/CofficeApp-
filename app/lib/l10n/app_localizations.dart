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

  /// No description provided for @comingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'This screen is on its way.'**
  String get comingSoonMessage;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get onboardingTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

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

  /// No description provided for @staffQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get staffQueueTitle;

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
