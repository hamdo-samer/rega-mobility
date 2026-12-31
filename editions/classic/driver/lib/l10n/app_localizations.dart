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

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Create Driver Account'**
  String get title;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @carModel.
  ///
  /// In en, this message translates to:
  /// **'Car Model'**
  String get carModel;

  /// No description provided for @carColor.
  ///
  /// In en, this message translates to:
  /// **'Car Color'**
  String get carColor;

  /// No description provided for @carNumber.
  ///
  /// In en, this message translates to:
  /// **'Car Number'**
  String get carNumber;

  /// No description provided for @carType.
  ///
  /// In en, this message translates to:
  /// **'Select Car Type'**
  String get carType;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginMsg.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login here'**
  String get loginMsg;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get noAccount;

  /// No description provided for @forgotPass.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPass;

  /// No description provided for @errName.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 6 characters.'**
  String get errName;

  /// No description provided for @errPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number is not valid.'**
  String get errPhone;

  /// No description provided for @errEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address is not valid.'**
  String get errEmail;

  /// No description provided for @errPass.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get errPass;

  /// No description provided for @errCarModel.
  ///
  /// In en, this message translates to:
  /// **'Please write your Car Model.'**
  String get errCarModel;

  /// No description provided for @errCarNumber.
  ///
  /// In en, this message translates to:
  /// **'Please write your Car Number.'**
  String get errCarNumber;

  /// No description provided for @errCarColor.
  ///
  /// In en, this message translates to:
  /// **'Please write your Car Color.'**
  String get errCarColor;

  /// No description provided for @errCarType.
  ///
  /// In en, this message translates to:
  /// **'Please select a Car Type.'**
  String get errCarType;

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

  /// No description provided for @sports.
  ///
  /// In en, this message translates to:
  /// **'Sports Car'**
  String get sports;

  /// No description provided for @no_internet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get no_internet;

  /// No description provided for @uploading_docs.
  ///
  /// In en, this message translates to:
  /// **'Verifying data...'**
  String get uploading_docs;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get pleaseWait;

  /// No description provided for @id_card.
  ///
  /// In en, this message translates to:
  /// **'ID Card Photo'**
  String get id_card;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s License'**
  String get license;

  /// No description provided for @car_doc.
  ///
  /// In en, this message translates to:
  /// **'Car Registration Documents'**
  String get car_doc;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @zip_code.
  ///
  /// In en, this message translates to:
  /// **'Zip Code'**
  String get zip_code;

  /// No description provided for @terms_agree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms and Conditions'**
  String get terms_agree;

  /// No description provided for @select_city.
  ///
  /// In en, this message translates to:
  /// **'Please select your city'**
  String get select_city;

  /// No description provided for @upload_id_err.
  ///
  /// In en, this message translates to:
  /// **'Please upload your ID card to proceed'**
  String get upload_id_err;

  /// No description provided for @upload_license_err.
  ///
  /// In en, this message translates to:
  /// **'Please upload your license to proceed'**
  String get upload_license_err;

  /// No description provided for @verification_pending.
  ///
  /// In en, this message translates to:
  /// **'Your account is under review by the administration'**
  String get verification_pending;

  /// No description provided for @registration_failed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed, please try again'**
  String get registration_failed;

  /// No description provided for @errIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email or phone number.'**
  String get errIdentifier;

  /// No description provided for @errLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Invalid login credentials.'**
  String get errLoginFailed;

  /// No description provided for @personal_info.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personal_info;

  /// No description provided for @car_info.
  ///
  /// In en, this message translates to:
  /// **'Car Details'**
  String get car_info;

  /// No description provided for @car_details.
  ///
  /// In en, this message translates to:
  /// **'Car Details'**
  String get car_details;

  /// No description provided for @verification.
  ///
  /// In en, this message translates to:
  /// **'The documents were verified.'**
  String get verification;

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

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get finish;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms and conditions'**
  String get errorRequired;

  /// No description provided for @errorNotRider.
  ///
  /// In en, this message translates to:
  /// **'This account is registered as a driver. Please use the Driver app.'**
  String get errorNotRider;

  /// No description provided for @errorNotDriver.
  ///
  /// In en, this message translates to:
  /// **'This account is not registered.'**
  String get errorNotDriver;

  /// No description provided for @errorNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your account is under review. You will be notified once activated.'**
  String get errorNotVerified;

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

  /// No description provided for @emailResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link has been sent to your email address.'**
  String get emailResetSent;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earnings;

  /// No description provided for @trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get trips;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @go_online.
  ///
  /// In en, this message translates to:
  /// **'GO ONLINE'**
  String get go_online;

  /// No description provided for @go_offline.
  ///
  /// In en, this message translates to:
  /// **'GO OFFLINE'**
  String get go_offline;

  /// No description provided for @new_trip_request.
  ///
  /// In en, this message translates to:
  /// **'New Trip Request'**
  String get new_trip_request;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @pickup_address.
  ///
  /// In en, this message translates to:
  /// **'Pickup Address'**
  String get pickup_address;

  /// No description provided for @dropoff_address.
  ///
  /// In en, this message translates to:
  /// **'Drop-off Address'**
  String get dropoff_address;

  /// No description provided for @waiting_user.
  ///
  /// In en, this message translates to:
  /// **'Waiting for User...'**
  String get waiting_user;

  /// No description provided for @send_offer.
  ///
  /// In en, this message translates to:
  /// **'Send Offer'**
  String get send_offer;

  /// No description provided for @active_trip.
  ///
  /// In en, this message translates to:
  /// **'Active Trip'**
  String get active_trip;

  /// No description provided for @no_internet_trip.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get no_internet_trip;

  /// No description provided for @payment_received.
  ///
  /// In en, this message translates to:
  /// **'Payment Received!'**
  String get payment_received;

  /// No description provided for @arrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrived;

  /// No description provided for @start_trip.
  ///
  /// In en, this message translates to:
  /// **'Start Trip'**
  String get start_trip;

  /// No description provided for @end_trip.
  ///
  /// In en, this message translates to:
  /// **'End Trip'**
  String get end_trip;

  /// No description provided for @finish_trip.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish_trip;

  /// No description provided for @rider.
  ///
  /// In en, this message translates to:
  /// **'Rider'**
  String get rider;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @no_messages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get no_messages;

  /// No description provided for @type_message.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get type_message;

  /// No description provided for @chat_input_hint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chat_input_hint;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @view_wallet.
  ///
  /// In en, this message translates to:
  /// **'View wallet details'**
  String get view_wallet;

  /// No description provided for @current_balance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get current_balance;

  /// No description provided for @total_earnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get total_earnings;

  /// No description provided for @trips_today.
  ///
  /// In en, this message translates to:
  /// **'Trips Today'**
  String get trips_today;

  /// No description provided for @earnings_today.
  ///
  /// In en, this message translates to:
  /// **'Earnings Today'**
  String get earnings_today;

  /// No description provided for @recent_transactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recent_transactions;

  /// No description provided for @no_transactions_yet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get no_transactions_yet;

  /// No description provided for @no_trips_yet.
  ///
  /// In en, this message translates to:
  /// **'No trips yet.'**
  String get no_trips_yet;

  /// No description provided for @withdraw_amount_hint.
  ///
  /// In en, this message translates to:
  /// **'Enter amount (e.g. 50)'**
  String get withdraw_amount_hint;

  /// No description provided for @request_withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Request Withdrawal'**
  String get request_withdrawal;

  /// No description provided for @insufficient_balance.
  ///
  /// In en, this message translates to:
  /// **'Sorry, your current balance is insufficient.'**
  String get insufficient_balance;

  /// No description provided for @withdrawal_success.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal request sent successfully'**
  String get withdrawal_success;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @image_updated.
  ///
  /// In en, this message translates to:
  /// **'Image updated successfully'**
  String get image_updated;

  /// No description provided for @image_upload_error.
  ///
  /// In en, this message translates to:
  /// **'Error occurred while uploading image'**
  String get image_upload_error;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @contact_support.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contact_support;

  /// No description provided for @support_msg.
  ///
  /// In en, this message translates to:
  /// **'How can we help you today?'**
  String get support_msg;

  /// No description provided for @support_center.
  ///
  /// In en, this message translates to:
  /// **'Support Center'**
  String get support_center;

  /// No description provided for @live_chat.
  ///
  /// In en, this message translates to:
  /// **'Live Chat'**
  String get live_chat;

  /// No description provided for @call_us.
  ///
  /// In en, this message translates to:
  /// **'Call Us'**
  String get call_us;

  /// No description provided for @email_us.
  ///
  /// In en, this message translates to:
  /// **'Email Us'**
  String get email_us;

  /// No description provided for @support_desc.
  ///
  /// In en, this message translates to:
  /// **'We are here to help you 24/7'**
  String get support_desc;

  /// No description provided for @err_send_failed.
  ///
  /// In en, this message translates to:
  /// **'Message failed to send, try again'**
  String get err_send_failed;

  /// No description provided for @err_auth_required.
  ///
  /// In en, this message translates to:
  /// **'Please login first'**
  String get err_auth_required;

  /// No description provided for @account_info.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get account_info;

  /// No description provided for @email_label.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email_label;

  /// No description provided for @phone_label.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone_label;

  /// No description provided for @driver_id.
  ///
  /// In en, this message translates to:
  /// **'Driver ID'**
  String get driver_id;

  /// No description provided for @withdrawal_pending_msg.
  ///
  /// In en, this message translates to:
  /// **'Request received. Funds will be transferred after admin confirmation within 24 hours.'**
  String get withdrawal_pending_msg;

  /// No description provided for @deposit_money.
  ///
  /// In en, this message translates to:
  /// **'Deposit Money'**
  String get deposit_money;

  /// No description provided for @wallet_updated.
  ///
  /// In en, this message translates to:
  /// **'Deposit request sent successfully'**
  String get wallet_updated;

  /// No description provided for @min_amount_error.
  ///
  /// In en, this message translates to:
  /// **'The minimum transaction amount is \$10.'**
  String get min_amount_error;

  /// No description provided for @deposit_pending_msg.
  ///
  /// In en, this message translates to:
  /// **'Deposit request sent. Your balance will be updated after admin confirmation.'**
  String get deposit_pending_msg;

  /// No description provided for @trip_fare.
  ///
  /// In en, this message translates to:
  /// **'Trip fare'**
  String get trip_fare;

  /// No description provided for @app_commission.
  ///
  /// In en, this message translates to:
  /// **'App Commission'**
  String get app_commission;

  /// No description provided for @driver_net.
  ///
  /// In en, this message translates to:
  /// **'Net Earnings'**
  String get driver_net;

  /// No description provided for @select_method.
  ///
  /// In en, this message translates to:
  /// **'Select Payment Method'**
  String get select_method;

  /// No description provided for @zain_cash.
  ///
  /// In en, this message translates to:
  /// **'ZainCash / Local Wallet'**
  String get zain_cash;

  /// No description provided for @credit_card.
  ///
  /// In en, this message translates to:
  /// **'Credit Card / Stripe'**
  String get credit_card;

  /// No description provided for @fare_details.
  ///
  /// In en, this message translates to:
  /// **'Fare details'**
  String get fare_details;

  /// No description provided for @processing_payment.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {method}...'**
  String processing_payment(String method);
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
