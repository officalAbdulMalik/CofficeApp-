// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Brewline';

  @override
  String get themeLight => 'Light';

  @override
  String get themeBarDark => 'Bar dark';

  @override
  String get navHome => 'Home';

  @override
  String get navMenu => 'Menu';

  @override
  String get navOrders => 'Orders';

  @override
  String get navAccount => 'Account';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonDecreaseQuantity => 'Less';

  @override
  String get commonIncreaseQuantity => 'More';

  @override
  String commonQuantityValue(int count) {
    return 'Quantity $count';
  }

  @override
  String commonStepDone(String step) {
    return '$step, done';
  }

  @override
  String commonStepCurrent(String step) {
    return '$step, in progress';
  }

  @override
  String commonStepPending(String step) {
    return '$step, not started';
  }

  @override
  String get commonSkip => 'Skip';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericMessage => 'Check your connection and try again.';

  @override
  String get errorNetwork =>
      'You\'re offline. Check your connection and try again.';

  @override
  String get errorUnauthorized =>
      'Your session ended. Sign in again to continue.';

  @override
  String get errorForbidden => 'You don\'t have access to this.';

  @override
  String get errorNotFound => 'We couldn\'t find that.';

  @override
  String get errorValidation => 'Some details need fixing.';

  @override
  String get errorSlotFull =>
      'That pickup time just filled up. Pick another time.';

  @override
  String get errorSoldOut => 'Something in your cart just sold out.';

  @override
  String get errorRateLimited =>
      'Too many tries. Wait a few minutes and try again.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Try again in a moment.';

  @override
  String get comingSoonMessage => 'This screen is on its way.';

  @override
  String get onboardingTitle => 'Welcome';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInBrowseAsGuest => 'Browse as guest';

  @override
  String get accountLogOut => 'Log out';

  @override
  String get staffQueueTitle => 'Queue';

  @override
  String get galleryTitle => 'Design system';

  @override
  String get gallerySectionColors => 'Colors';

  @override
  String get gallerySectionType => 'Type';

  @override
  String get gallerySectionButtons => 'Buttons';

  @override
  String get gallerySectionCards => 'Cards and rows';

  @override
  String get gallerySectionPickers => 'Pickers';

  @override
  String get gallerySectionProgress => 'Progress';

  @override
  String get gallerySectionStates => 'States';

  @override
  String get gallerySampleHeading => 'What can we make you?';

  @override
  String get gallerySampleBody =>
      'Double espresso with condensed milk. Sweet and creamy.';

  @override
  String get galleryOrderAgain => 'Order again';

  @override
  String get galleryAddToCart => 'Add to cart';

  @override
  String get galleryLogOut => 'Log out';

  @override
  String get galleryLogOutTitle => 'Log out of Brewline?';

  @override
  String get galleryLogOutMessage =>
      'Your stamps and order history stay saved. Sign in again with your phone number any time.';

  @override
  String get galleryDeleteAccount => 'Delete my account';

  @override
  String get galleryBranchName => 'Ember · Saddar';

  @override
  String get galleryBranchStatus => 'Open · ready in about 6 min';

  @override
  String get galleryChange => 'Change';

  @override
  String get galleryYourUsual => 'Your usual';

  @override
  String get galleryUsualItem => 'Oat Flat White · Large';

  @override
  String get galleryCoffeePass => 'Coffee Pass';

  @override
  String get galleryCoffeePassBody =>
      'One drink every day for one monthly price. Cancel any time.';

  @override
  String get galleryPaymentMethods => 'Payment methods';

  @override
  String get galleryPaymentCard => 'Visa ···· 4417';

  @override
  String get galleryOrderNotifications => 'Order notifications';

  @override
  String get galleryOrderNotificationsHint => 'When your drink is ready';

  @override
  String get gallerySize => 'Size';

  @override
  String get gallerySizeSmall => 'Small';

  @override
  String get gallerySizeMedium => 'Medium';

  @override
  String get gallerySizeLarge => 'Large';

  @override
  String galleryOunces(int oz) {
    return '$oz oz';
  }

  @override
  String get galleryPickupTime => 'Pickup time';

  @override
  String get gallerySlotAsap => 'ASAP';

  @override
  String get gallerySlotFull => 'Full';

  @override
  String galleryStampsProgress(int count, int goal) {
    return '$count of $goal stamps';
  }

  @override
  String get galleryStepReceived => 'Received';

  @override
  String get galleryStepMaking => 'Making';

  @override
  String get galleryStepReady => 'Ready';

  @override
  String get galleryEmptyTitle => 'No orders yet';

  @override
  String get galleryEmptyMessage => 'Your past orders will show up here.';

  @override
  String get galleryBrowseMenu => 'Browse the menu';
}
