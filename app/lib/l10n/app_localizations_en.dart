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
  String get signInBrowseAsGuest => 'Browse as guest';

  @override
  String get accountLogOut => 'Log out';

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

  @override
  String signInStepOf(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get signInPhoneTitle => 'Sign in with your phone';

  @override
  String get signInPhoneBody =>
      'We will text you a 4-digit code. No password to remember.';

  @override
  String get signInPhoneLabel => 'Phone number';

  @override
  String get signInPhoneHint => '300 1234567';

  @override
  String get signInPhoneError => 'Enter your 10-digit mobile number.';

  @override
  String get signInCountryCode => '+92';

  @override
  String get signInSendCode => 'Send code';

  @override
  String get signInCodeTitle => 'Enter the code';

  @override
  String signInCodeSentTo(String phone) {
    return 'Sent to $phone';
  }

  @override
  String get signInCodeLabel => '4-digit code';

  @override
  String get signInCodeError => 'That code didn\'t match. Try again.';

  @override
  String get signInCodeMissing => 'Didn\'t get it?';

  @override
  String signInResendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get signInResend => 'Resend code';

  @override
  String get signInVerify => 'Verify';

  @override
  String get signInProfileTitle => 'What should we call you?';

  @override
  String get signInProfileBody => 'Your name goes on your cup.';

  @override
  String get signInNameLabel => 'Your name';

  @override
  String get signInNameHint => 'Sara';

  @override
  String get signInBirthdayLabel => 'Birthday';

  @override
  String get signInBirthdayHint => 'Optional · for your free birthday drink';

  @override
  String get signInBirthdayPlaceholder => 'Add your birthday';

  @override
  String get signInStartOrdering => 'Start ordering';

  @override
  String get signInLegal =>
      'By continuing you agree to the Terms and Privacy Policy.';

  @override
  String get onboardingOrderTitle => 'Order ahead, skip the line';

  @override
  String get onboardingOrderBody =>
      'Choose your drink on the app. It is made before you arrive.';

  @override
  String get onboardingPickupTitle => 'Pick up when it suits you';

  @override
  String get onboardingPickupBody =>
      'Choose ASAP or a time. We tell you the moment it is ready.';

  @override
  String get onboardingRewardsTitle => 'Every 10th drink is free';

  @override
  String get onboardingRewardsBody =>
      'Each drink earns a stamp. Rewards are added to your account automatically.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String onboardingPageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String get cartTitle => 'Your cart';

  @override
  String get cartRemove => 'Remove';

  @override
  String cartQty(int count) {
    return '×$count';
  }

  @override
  String cartPickupAtBranch(String branch) {
    return 'Pickup at $branch';
  }

  @override
  String cartPickupAsap(int minutes) {
    return 'As soon as possible · ~$minutes min';
  }

  @override
  String cartPickupAt(String time) {
    return 'At $time';
  }

  @override
  String get cartChange => 'Change';

  @override
  String get cartDone => 'Done';

  @override
  String get cartSlotAsap => 'ASAP';

  @override
  String get cartSlotFull => 'Full';

  @override
  String get cartSlotsHint =>
      'Greyed times are full. We only offer times the bar can make.';

  @override
  String get cartSlotsError =>
      'We couldn\'t load pickup times. ASAP still works.';

  @override
  String get cartBusyNote =>
      'The bar is busy, so pickup is about 10 minutes later.';

  @override
  String get cartPausedMessage =>
      'App ordering is paused for a moment. Order at the counter, or try again soon.';

  @override
  String get cartPayWith => 'Pay with';

  @override
  String get cartPayAtCheckout => 'Sign in to choose a card';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartTax => 'Tax';

  @override
  String get cartTotal => 'Total';

  @override
  String cartStampsToEarn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You will earn $count stamps',
      one: 'You will earn 1 stamp',
    );
    return '$_temp0';
  }

  @override
  String cartPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get cartSignInToPay => 'Sign in to pay';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyMessage => 'Pick a drink and it will show up here.';

  @override
  String get cartBrowseMenu => 'Browse the menu';

  @override
  String get menuSearchHint => 'Search drinks and food';

  @override
  String get menuSoldOutToday => 'Sold out today';

  @override
  String menuViewCart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'View cart · $_temp0';
  }

  @override
  String get menuNoResults => 'Nothing matches that';

  @override
  String get menuNoResultsHint => 'Try another word, like latte or croissant.';

  @override
  String get customizeFree => 'Free';

  @override
  String customizePriceDelta(String price) {
    return '+$price';
  }

  @override
  String get customizeExtras => 'Extras';

  @override
  String get customizeExtrasHint => 'Shots, syrup, sweetness · optional';

  @override
  String get customizeExtrasAdd => 'Add';

  @override
  String get customizeExtrasEdit => 'Edit';

  @override
  String get customizeExtrasSheetTitle => 'Add extras';

  @override
  String customizeExtrasLimit(int max) {
    return 'Pick up to $max.';
  }

  @override
  String get customizeExtrasDone => 'Done';

  @override
  String get customizeAddToCart => 'Add to cart';

  @override
  String customizeAdded(String item) {
    return '$item added to your cart';
  }

  @override
  String get customizeViewCart => 'View cart';

  @override
  String get customizeNotFound => 'This item is no longer on the menu.';

  @override
  String ordersActiveTab(int count) {
    return 'Active ($count)';
  }

  @override
  String get ordersPastTab => 'Past';

  @override
  String get ordersToday => 'Today';

  @override
  String get ordersYesterday => 'Yesterday';

  @override
  String get ordersReorder => 'Reorder';

  @override
  String get ordersReorderUnavailable =>
      'Those items aren\'t available right now.';

  @override
  String get ordersPickedUp => 'picked up';

  @override
  String get ordersFreeReward => 'free reward';

  @override
  String get ordersCancelled => 'Cancelled';

  @override
  String get ordersGuestTitle => 'Sign in to see your orders';

  @override
  String get ordersGuestMessage =>
      'Your active and past orders show up here once you sign in.';

  @override
  String get ordersSignIn => 'Sign in';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersNoActiveTitle => 'Nothing on the way';

  @override
  String get ordersEmptyMessage => 'Your orders will show up here.';

  @override
  String get orderStatusReceived => 'Received';

  @override
  String get orderStatusMaking => 'Making';

  @override
  String get orderStepReady => 'Ready';

  @override
  String orderStatusReadyShelf(String shelf) {
    return 'ready on shelf $shelf';
  }

  @override
  String orderTitle(String code) {
    return 'Order $code';
  }

  @override
  String get orderNotFound => 'We couldn\'t find this order.';

  @override
  String orderReadyAt(String time) {
    return 'Ready at about $time';
  }

  @override
  String get orderReadyNow => 'Ready now';

  @override
  String get orderReceivedTitle => 'We got your order';

  @override
  String get orderReceivedBody =>
      'The bar will start it in a moment. We will notify you when it is on the shelf.';

  @override
  String get orderMakingTitle => 'Making your drinks';

  @override
  String get orderMakingBody =>
      'We will notify you when it is on the shelf. Skip the queue and go straight to pickup.';

  @override
  String get orderReadyTitle => 'Your order is ready';

  @override
  String orderReadyBody(String shelf) {
    return 'It is waiting on shelf $shelf. Skip the queue and grab it.';
  }

  @override
  String get orderPickedUpTitle => 'Enjoy your drinks';

  @override
  String get orderPickedUpBody =>
      'Thanks for ordering with us. Your stamps are on their way.';

  @override
  String get orderCancelledTitle => 'Order cancelled';

  @override
  String get orderCancelledBody =>
      'This order was cancelled. You have not been charged.';

  @override
  String get orderPickupShelf => 'Pickup shelf';

  @override
  String get orderShelfPending => 'When ready';

  @override
  String get orderNameOnCup => 'Name on cup';

  @override
  String get orderViewDetails => 'View order details';

  @override
  String get orderRunningLate => 'I\'m running late';

  @override
  String orderLateConfirmed(String time) {
    return 'We told the bar. Pickup moved to $time.';
  }

  @override
  String get orderTaxIncluded => 'Tax included';

  @override
  String get orderBranch => 'Branch';

  @override
  String get orderPaidWith => 'Paid with';

  @override
  String get orderStampsEarned => 'Stamps earned';

  @override
  String orderStampsValue(int count) {
    return '+$count';
  }

  @override
  String get orderGetReceipt => 'Get receipt';

  @override
  String get orderReportProblem => 'Report a problem';

  @override
  String get orderAgain => 'Order this again';

  @override
  String orderPickedUpAt(String day, String time) {
    return 'Picked up $day at $time';
  }

  @override
  String get orderInProgress => 'In progress';

  @override
  String get accountGuestTitle => 'You\'re browsing as a guest';

  @override
  String get accountGuestMessage =>
      'Sign in to save your usual, collect stamps and see your orders.';

  @override
  String get accountEdit => 'Edit';

  @override
  String get accountRewards => 'Rewards & Coffee Pass';

  @override
  String accountRewardsSummary(int stamps, int rewards) {
    String _temp0 = intl.Intl.pluralLogic(
      rewards,
      locale: localeName,
      other: '$rewards rewards ready',
      one: '1 reward ready',
      zero: 'no rewards yet',
    );
    return '$stamps stamps · $_temp0';
  }

  @override
  String get accountPaymentMethods => 'Payment methods';

  @override
  String get accountNoCard => 'No card saved';

  @override
  String get accountFavouriteBranch => 'Favourite branch';

  @override
  String get accountOrderNotifications => 'Order notifications';

  @override
  String get accountOrderNotificationsHint => 'When your drink is ready';

  @override
  String get accountHelp => 'Help & support';

  @override
  String get accountPrivacy => 'Privacy & terms';

  @override
  String get accountLogOutTitle => 'Log out of Brewline?';

  @override
  String get accountLogOutMessage =>
      'Your stamps and order history stay saved. Sign in again with your phone number any time.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String get deleteBody =>
      'This can\'t be undone. When you delete your account you lose:';

  @override
  String deleteLoseStamps(int stamps, int rewards) {
    String _temp0 = intl.Intl.pluralLogic(
      rewards,
      locale: localeName,
      other: '$rewards rewards ready to use',
      one: '1 reward ready to use',
      zero: 'your progress to a free drink',
    );
    return '$stamps stamps and $_temp0';
  }

  @override
  String get deleteLoseHistory => 'Your order history and saved usual';

  @override
  String get deleteLoseCards => 'Saved cards and profile details';

  @override
  String get deletePurgeNote =>
      'We delete your personal data within 30 days. Receipts we must keep for tax are stored without your name.';

  @override
  String get deleteConfirmCheckbox =>
      'I understand my stamps and rewards will be lost.';

  @override
  String get deleteConfirm => 'Delete my account';

  @override
  String get deleteKeep => 'Keep my account';

  @override
  String get homeTitle => 'What can we make you?';

  @override
  String homeBranchOpen(int minutes) {
    return 'Open · ready in about $minutes min';
  }

  @override
  String get homeBranchPaused => 'App orders paused · order at the counter';

  @override
  String get homePickBranch => 'Pick a branch';

  @override
  String get homeYourUsual => 'Your usual';

  @override
  String homeUsualMore(int count) {
    return '+$count more';
  }

  @override
  String get homeOrderAgain => 'Order again';

  @override
  String homeStampsProgress(int count, int goal) {
    return '$count of $goal stamps';
  }

  @override
  String get homeSeeRewards => 'See rewards';

  @override
  String homeStampsToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more drinks until a free one',
      one: '1 more drink until a free one',
      zero: 'Your free drink is ready',
    );
    return '$_temp0';
  }

  @override
  String get homeGuestStamps =>
      'Sign in to collect stamps. Every 10th drink is free.';

  @override
  String get homePopular => 'Popular today';

  @override
  String get homeFullMenu => 'Full menu';

  @override
  String homeAddItem(String item) {
    return 'Add $item';
  }

  @override
  String homeGreeting(String period, String name) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'Good morning, $name',
      'afternoon': 'Good afternoon, $name',
      'other': 'Good evening, $name',
    });
    return '$_temp0';
  }

  @override
  String homeGreetingGuest(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'Good morning',
      'afternoon': 'Good afternoon',
      'other': 'Good evening',
    });
    return '$_temp0';
  }

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get rewardsStamps => 'stamps';

  @override
  String rewardsNextFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more drinks and your next one is free.',
      one: '1 more drink and your next one is free.',
      zero: 'Your free drink is ready to use.',
    );
    return '$_temp0';
  }

  @override
  String get rewardsReady => 'Ready to use';

  @override
  String rewardsUseBefore(String detail, String date) {
    return '$detail · use it at checkout before $date';
  }

  @override
  String get rewardsCoffeePass => 'Coffee Pass';

  @override
  String get rewardsCoffeePassBody =>
      'One drink every day for one monthly price. Cancel any time.';

  @override
  String get rewardsSeeCoffeePass => 'See the Coffee Pass';

  @override
  String get rewardsHowItWorks => 'How it works';

  @override
  String rewardsHowStamps(int goal) {
    return '1 stamp for every drink · $goal stamps = 1 free drink';
  }

  @override
  String get rewardsHowInvite => 'Invite a friend: you both get 2 stamps';

  @override
  String get posTitle => 'Counter';

  @override
  String posSignedIn(String name) {
    return '$name · on shift';
  }

  @override
  String get posDayClose => 'Day close';

  @override
  String get posSearchHint => 'Search menu';

  @override
  String posBarWait(int minutes) {
    return 'Bar wait ~$minutes min';
  }

  @override
  String get posSoldOut => 'Sold out';

  @override
  String get posTopSeller => 'Top seller';

  @override
  String get posNewOrder => 'New order';

  @override
  String get posEmptyTitle => 'Tap an item to start an order';

  @override
  String get posLoyaltyHint => 'Customer phone for stamps';

  @override
  String get posLoyaltyFind => 'Find customer';

  @override
  String get posLoyaltyMissed => 'No member with that number.';

  @override
  String posMemberStamps(int count) {
    return '$count stamps';
  }

  @override
  String posMemberNextFree(int count) {
    return '$count stamps · next drink free';
  }

  @override
  String get posRemoveMember => 'Remove customer';

  @override
  String get posTipTitle => 'Tip for the team';

  @override
  String get posTipNone => 'None';

  @override
  String posTipPercent(int percent) {
    return '$percent%';
  }

  @override
  String get posTip => 'Tip';

  @override
  String get posPayCard => 'Card';

  @override
  String get posPayCash => 'Cash';

  @override
  String get posPayQr => 'QR pay';

  @override
  String get posPayHint => 'Sends to the bar queue.';

  @override
  String get posWalkIn => 'Walk-in';

  @override
  String posSent(String code) {
    return 'Order $code sent to the bar';
  }

  @override
  String get queueTitle => 'Orders';

  @override
  String queueSubtitle(String branch, String barista, int minutes) {
    return '$branch · $barista on bar · wait about $minutes min';
  }

  @override
  String get queueAppOrders => 'App orders';

  @override
  String get queueModeOn => 'On';

  @override
  String get queueModeBusy => 'Busy';

  @override
  String get queueModeOff => 'Off';

  @override
  String get queueModeOnNote => 'New app orders come in normally.';

  @override
  String get queueModeBusyNote => 'New app orders get 10 extra minutes.';

  @override
  String get queueModeOffNote =>
      'App ordering is paused. The counter still works.';

  @override
  String get queueColumnNew => 'New';

  @override
  String get queueColumnMaking => 'Making';

  @override
  String get queueColumnReady => 'Ready';

  @override
  String get queueStart => 'Start';

  @override
  String get queueReady => 'Ready';

  @override
  String get queuePickedUp => 'Picked up';

  @override
  String queueShelf(String shelf) {
    return 'Shelf $shelf';
  }

  @override
  String queueChannelApp(String time) {
    return 'App · $time';
  }

  @override
  String get queueChannelWeb => 'Web';

  @override
  String get queueChannelCounter => 'Counter';

  @override
  String get queueChannelTable => 'Table';

  @override
  String get queueJustNow => 'just now';

  @override
  String queueMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String queueWaitingMinutes(int minutes) {
    return 'waiting $minutes min';
  }

  @override
  String get queueSoldOut => 'Sold out:';

  @override
  String get queueMarkSoldOut => 'Mark item sold out';

  @override
  String get queueMarkSoldOutTitle => 'Mark an item sold out';

  @override
  String queueBackInStock(String item) {
    return 'Mark $item back in stock';
  }

  @override
  String get queueOnline => 'Online';

  @override
  String get staffOpenPos => 'Counter POS';

  @override
  String get staffOpenQueue => 'Bar queue';
}
