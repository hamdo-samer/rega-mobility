// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get login => 'Login';

  @override
  String get createAccount => 'Create a new account';

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signUp => 'Sign Up';

  @override
  String get createAccountBtn => 'Create Account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Login here';

  @override
  String get dontHaveAccount => 'Don\'t have an account? Sign Up here';

  @override
  String get errorRequired => 'All fields are required';

  @override
  String get errorEmail => 'Invalid email format';

  @override
  String get errorPassword => 'Password must be at least 8 characters';

  @override
  String get errorName => 'Name must be at least 6 characters';

  @override
  String get errorPhone =>
      'Invalid phone number (must start with 05, 7, or 9 and have a valid length)';

  @override
  String get googleSignIn => 'Sign in with Google';

  @override
  String get errorEmailInUse => 'This email is already registered.';

  @override
  String get errorInvalidCredential => 'Invalid email or password.';

  @override
  String get errorDefault => 'An error occurred, please try again.';

  @override
  String get errorUserDisabled => 'This account has been disabled.';

  @override
  String get errorTooManyRequests =>
      'Too many failed attempts. Try again later.';

  @override
  String get errorNetwork => 'No internet connection.';

  @override
  String get errorLocationServiceDisabled =>
      'Location services are disabled. Please enable them.';

  @override
  String get errorLocationPermissionDenied => 'Location permission denied.';

  @override
  String get errorLocationPermissionPermanent =>
      'Location permissions are permanently denied. Please enable them from settings.';

  @override
  String get myLocation => 'My Current Location';

  @override
  String get whereTo => 'Where to?';

  @override
  String get loadingAddress => 'Loading your address...';

  @override
  String get history => 'Trip History';

  @override
  String get logout => 'Sign Out';

  @override
  String get office => 'Office';

  @override
  String get home => 'Home';

  @override
  String get setDropOffLocation => 'Set Drop-off Location';

  @override
  String get pickupLocation => 'Pickup Location';

  @override
  String get searchHere => 'Search here...';

  @override
  String get addHomeAddress => 'Add Home Address';

  @override
  String get addWorkAddress => 'Add Work Address';

  @override
  String get pleaseWait => 'please wait...';

  @override
  String get chooseLocation => 'Choose Destination';

  @override
  String get phoneRequiredTitle => 'Phone Number Required';

  @override
  String get phoneRequiredBody =>
      'Please add your phone number to proceed with your ride request.';

  @override
  String get enterPhoneNumber => 'Enter phone number';

  @override
  String get chooseCar => 'Choose your car';

  @override
  String get car_x => 'Economy';

  @override
  String get car_xl => 'Family / XL';

  @override
  String get car_suv => 'SUV';

  @override
  String get sport_car => 'Sports Car';

  @override
  String get estimatedDistance => 'Estimated Distance';

  @override
  String get estimatedTime => 'Estimated Time';

  @override
  String get estimatedPrice => 'Estimated Fare';

  @override
  String get requestRide => 'Request RÊGA Now';

  @override
  String get biddingTitle => 'Bidding System';

  @override
  String get proposedFare => 'Your Proposed Fare';

  @override
  String get confirmBid => 'Confirm Price';

  @override
  String get driverBids => 'Driver Offers';

  @override
  String get noBidsYet => 'Waiting for drivers...';

  @override
  String get bidAccepted => 'Accept Offer';

  @override
  String get tripChatTitle => 'Trip Chat';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get paymentTitle => 'Payment Method';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentWallet => 'Wallet';

  @override
  String get paymentShamCash => 'ShamCash';

  @override
  String get paymentZainCash => 'ZainCash';

  @override
  String get paymentSuccess => 'Payment details updated successfully';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsChangePhoto => 'Change profile photo';

  @override
  String get settingsSaveProfile => 'Save profile';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageArabic => 'Arabic';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageTurkish => 'Turkish';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get noRideHistory => 'No past rides yet';

  @override
  String get rideStatus => 'Status';

  @override
  String get selectLanguageTitle => 'Select language';

  @override
  String get tripCompleted => 'Completed';

  @override
  String get tripCancelled => 'Cancelled';

  @override
  String get savePhone => 'Save & Continue';

  @override
  String get errorNotRider => 'This account is not registered';

  @override
  String get forgotPass => 'Forgot Password?';

  @override
  String get emailResetSent =>
      'Password reset link has been sent to your email address.';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get errorNot => 'The user is not on the list.';

  @override
  String get cancelRide => 'Cancel Ride';

  @override
  String get confirmPayment => 'Confirm Payment';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get wallet => 'Wallet';

  @override
  String get currentBalance => 'Current Balance';

  @override
  String get topUpWallet => 'Top Up Wallet';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get newMessage => 'New message';

  @override
  String get rateDriver => 'Rate driver';

  @override
  String get submitFeedback => 'Submit feedback';

  @override
  String get paymentWaiting => 'Waiting for payment...';

  @override
  String get driverArrived => 'Driver arrived';

  @override
  String get tripStartedState => 'Trip started';

  @override
  String get rideCancelled => 'Ride Cancelled';

  @override
  String get phoneAlreadyExists =>
      'This phone number is already registered to another account';

  @override
  String get noInternet => 'No Internet Connection!';

  @override
  String get supportCenter => 'Support Center';

  @override
  String get howCanWeHelp => 'How can we help you today?';

  @override
  String get emailSupport => 'Email Support';

  @override
  String get phoneSupport => 'Call Us';

  @override
  String get liveChat => 'Live Chat';

  @override
  String get callUs => 'Call Us';

  @override
  String get no_messages => 'No messages yet.';

  @override
  String get driver => 'Driver';

  @override
  String get type_message => 'Type a message...';

  @override
  String get available247 => 'Available 24/7';

  @override
  String get selectCarFirst => 'Please select a vehicle first';

  @override
  String get savedPlaces => 'Saved Places';

  @override
  String get otherPlaces => 'Other Places';

  @override
  String get work => 'Work';

  @override
  String get select_method => 'Select Top-up Method';

  @override
  String get zain_cash => 'ZainCash';

  @override
  String get err_send_failed => 'Message failed to send, try again';

  @override
  String get credit_card => 'Credit Card';

  @override
  String processing_payment(String method) {
    return 'Connecting to $method...';
  }

  @override
  String get driverOffers => 'Driver Offers';

  @override
  String get accept => 'Accept';

  @override
  String get waitingForBids => 'Waiting for driver offers...';
}
