import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get createAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccountBtn.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountBtn;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login here'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up here'**
  String get dontHaveAccount;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'All fields are required'**
  String get errorRequired;

  /// No description provided for @errorEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get errorEmail;

  /// No description provided for @errorPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get errorPassword;

  /// No description provided for @errorName.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 6 characters'**
  String get errorName;

  /// No description provided for @errorPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number (must start with 05, 7, or 9 and have a valid length)'**
  String get errorPhone;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get googleSignIn;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get errorEmailInUse;

  /// No description provided for @errorInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get errorInvalidCredential;

  /// No description provided for @errorDefault.
  ///
  /// In en, this message translates to:
  /// **'An error occurred, please try again.'**
  String get errorDefault;

  /// No description provided for @errorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get errorUserDisabled;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Try again later.'**
  String get errorTooManyRequests;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errorNetwork;

  /// No description provided for @errorLocationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled. Please enable them.'**
  String get errorLocationServiceDisabled;

  /// No description provided for @errorLocationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get errorLocationPermissionDenied;

  /// No description provided for @errorLocationPermissionPermanent.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are permanently denied. Please enable them from settings.'**
  String get errorLocationPermissionPermanent;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My Current Location'**
  String get myLocation;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get whereTo;

  /// No description provided for @loadingAddress.
  ///
  /// In en, this message translates to:
  /// **'Loading your address...'**
  String get loadingAddress;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'Trip History'**
  String get history;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get logout;

  /// No description provided for @office.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get office;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @setDropOffLocation.
  ///
  /// In en, this message translates to:
  /// **'Set Drop-off Location'**
  String get setDropOffLocation;

  /// No description provided for @pickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup Location'**
  String get pickupLocation;

  /// No description provided for @searchHere.
  ///
  /// In en, this message translates to:
  /// **'Search here...'**
  String get searchHere;

  /// No description provided for @addHomeAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Home Address'**
  String get addHomeAddress;

  /// No description provided for @addWorkAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Work Address'**
  String get addWorkAddress;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'please wait...'**
  String get pleaseWait;

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose Destination'**
  String get chooseLocation;

  /// No description provided for @phoneRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone Number Required'**
  String get phoneRequiredTitle;

  /// No description provided for @phoneRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Please add your phone number to proceed with your ride request.'**
  String get phoneRequiredBody;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumber;

  /// No description provided for @chooseCar.
  ///
  /// In en, this message translates to:
  /// **'Choose your car'**
  String get chooseCar;

  /// No description provided for @car_x.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get car_x;

  /// No description provided for @car_xl.
  ///
  /// In en, this message translates to:
  /// **'Family / XL'**
  String get car_xl;

  /// No description provided for @car_suv.
  ///
  /// In en, this message translates to:
  /// **'SUV'**
  String get car_suv;

  /// No description provided for @sport_car.
  ///
  /// In en, this message translates to:
  /// **'Sports Car'**
  String get sport_car;

  /// No description provided for @estimatedDistance.
  ///
  /// In en, this message translates to:
  /// **'Estimated Distance'**
  String get estimatedDistance;

  /// No description provided for @estimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated Time'**
  String get estimatedTime;

  /// No description provided for @estimatedPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated Fare'**
  String get estimatedPrice;

  /// No description provided for @requestRide.
  ///
  /// In en, this message translates to:
  /// **'Request RÊGA Now'**
  String get requestRide;

  /// No description provided for @biddingTitle.
  ///
  /// In en, this message translates to:
  /// **'Bidding System'**
  String get biddingTitle;

  /// No description provided for @proposedFare.
  ///
  /// In en, this message translates to:
  /// **'Your Proposed Fare'**
  String get proposedFare;

  /// No description provided for @confirmBid.
  ///
  /// In en, this message translates to:
  /// **'Confirm Price'**
  String get confirmBid;

  /// No description provided for @driverBids.
  ///
  /// In en, this message translates to:
  /// **'Driver Offers'**
  String get driverBids;

  /// No description provided for @noBidsYet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for drivers...'**
  String get noBidsYet;

  /// No description provided for @bidAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accept Offer'**
  String get bidAccepted;

  /// No description provided for @tripChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip Chat'**
  String get tripChatTitle;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentTitle;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get paymentWallet;

  /// No description provided for @paymentShamCash.
  ///
  /// In en, this message translates to:
  /// **'ShamCash'**
  String get paymentShamCash;

  /// No description provided for @paymentZainCash.
  ///
  /// In en, this message translates to:
  /// **'ZainCash'**
  String get paymentZainCash;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment details updated successfully'**
  String get paymentSuccess;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get settingsChangePhoto;

  /// No description provided for @settingsSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get settingsSaveProfile;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get settingsLanguageTurkish;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @noRideHistory.
  ///
  /// In en, this message translates to:
  /// **'No past rides yet'**
  String get noRideHistory;

  /// No description provided for @rideStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get rideStatus;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguageTitle;

  /// No description provided for @tripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tripCompleted;

  /// No description provided for @tripCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tripCancelled;

  /// No description provided for @savePhone.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get savePhone;

  /// No description provided for @errorNotRider.
  ///
  /// In en, this message translates to:
  /// **'This account is not registered'**
  String get errorNotRider;

  /// No description provided for @forgotPass.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPass;

  /// No description provided for @emailResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link has been sent to your email address.'**
  String get emailResetSent;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @errorNot.
  ///
  /// In en, this message translates to:
  /// **'The user is not on the list.'**
  String get errorNot;

  /// No description provided for @cancelRide.
  ///
  /// In en, this message translates to:
  /// **'Cancel Ride'**
  String get cancelRide;

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get confirmPayment;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get currentBalance;

  /// No description provided for @topUpWallet.
  ///
  /// In en, this message translates to:
  /// **'Top Up Wallet'**
  String get topUpWallet;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// No description provided for @rateDriver.
  ///
  /// In en, this message translates to:
  /// **'Rate driver'**
  String get rateDriver;

  /// No description provided for @submitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Submit feedback'**
  String get submitFeedback;

  /// No description provided for @paymentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment...'**
  String get paymentWaiting;

  /// No description provided for @driverArrived.
  ///
  /// In en, this message translates to:
  /// **'Driver arrived'**
  String get driverArrived;

  /// No description provided for @tripStartedState.
  ///
  /// In en, this message translates to:
  /// **'Trip started'**
  String get tripStartedState;

  /// No description provided for @rideCancelled.
  ///
  /// In en, this message translates to:
  /// **'Ride Cancelled'**
  String get rideCancelled;

  /// No description provided for @phoneAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered to another account'**
  String get phoneAlreadyExists;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection!'**
  String get noInternet;

  /// No description provided for @supportCenter.
  ///
  /// In en, this message translates to:
  /// **'Support Center'**
  String get supportCenter;

  /// No description provided for @howCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help you today?'**
  String get howCanWeHelp;

  /// No description provided for @emailSupport.
  ///
  /// In en, this message translates to:
  /// **'Email Support'**
  String get emailSupport;

  /// No description provided for @phoneSupport.
  ///
  /// In en, this message translates to:
  /// **'Call Us'**
  String get phoneSupport;

  /// No description provided for @liveChat.
  ///
  /// In en, this message translates to:
  /// **'Live Chat'**
  String get liveChat;

  /// No description provided for @callUs.
  ///
  /// In en, this message translates to:
  /// **'Call Us'**
  String get callUs;

  /// No description provided for @no_messages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get no_messages;

  /// No description provided for @driver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driver;

  /// No description provided for @type_message.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get type_message;

  /// No description provided for @available247.
  ///
  /// In en, this message translates to:
  /// **'Available 24/7'**
  String get available247;

  /// No description provided for @selectCarFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a vehicle first'**
  String get selectCarFirst;

  /// No description provided for @savedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved Places'**
  String get savedPlaces;

  /// No description provided for @otherPlaces.
  ///
  /// In en, this message translates to:
  /// **'Other Places'**
  String get otherPlaces;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @select_method.
  ///
  /// In en, this message translates to:
  /// **'Select Top-up Method'**
  String get select_method;

  /// No description provided for @zain_cash.
  ///
  /// In en, this message translates to:
  /// **'ZainCash'**
  String get zain_cash;

  /// No description provided for @err_send_failed.
  ///
  /// In en, this message translates to:
  /// **'Message failed to send, try again'**
  String get err_send_failed;

  /// No description provided for @credit_card.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get credit_card;

  /// No description provided for @processing_payment.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {method}...'**
  String processing_payment(String method);

  /// No description provided for @driverOffers.
  ///
  /// In en, this message translates to:
  /// **'Driver Offers'**
  String get driverOffers;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @waitingForBids.
  ///
  /// In en, this message translates to:
  /// **'Waiting for driver offers...'**
  String get waitingForBids;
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
      <String>['ar', 'en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
