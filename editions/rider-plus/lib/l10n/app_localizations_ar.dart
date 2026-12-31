// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب جديد';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signUp => 'تسجيل جديد';

  @override
  String get createAccountBtn => 'إنشاء الحساب';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ سجل دخولك هنا';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟ سجل هنا';

  @override
  String get errorRequired => 'جميع الحقول مطلوبة';

  @override
  String get errorEmail => 'صيغة البريد الإلكتروني غير صحيحة';

  @override
  String get errorPassword => 'يجب أن تكون كلمة المرور ٨ أحرف على الأقل';

  @override
  String get errorName => 'يجب أن يكون الاسم ٦ أحرف على الأقل';

  @override
  String get errorPhone =>
      'رقم الهاتف غير صحيح (يجب أن يبدأ بـ 05 أو 7 أو 9 وبطول مناسب)';

  @override
  String get googleSignIn => 'تسجيل الدخول بواسطة جوجل';

  @override
  String get errorEmailInUse => 'هذا البريد مسجل بالفعل.';

  @override
  String get errorInvalidCredential => 'البريد أو كلمة المرور غير صحيحة.';

  @override
  String get errorDefault => 'حدث خطأ، يرجى المحاولة مرة أخرى.';

  @override
  String get errorUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة خاطئة، يرجى المحاولة لاحقاً.';

  @override
  String get errorNetwork => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get errorLocationServiceDisabled =>
      'خدمات الموقع معطلة. يرجى تفعيلها من إعدادات الهاتف.';

  @override
  String get errorLocationPermissionDenied => 'تم رفض الإذن بالوصول للموقع.';

  @override
  String get errorLocationPermissionPermanent =>
      'صلاحية الموقع مرفوضة دائماً. يرجى تفعيلها يدوياً من الإعدادات.';

  @override
  String get myLocation => 'موقعي الحالي';

  @override
  String get whereTo => 'إلى أين؟';

  @override
  String get loadingAddress => 'جاري تحميل العنوان...';

  @override
  String get history => 'الرحلات السابقة';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get office => 'المكتب';

  @override
  String get home => 'المنزل';

  @override
  String get setDropOffLocation => 'تحديد وجهة الوصول';

  @override
  String get pickupLocation => 'موقع الركوب';

  @override
  String get searchHere => 'ابحث هنا...';

  @override
  String get addHomeAddress => 'أضف عنوان المنزل';

  @override
  String get addWorkAddress => 'أضف عنوان المكتب';

  @override
  String get pleaseWait => 'يرجى الانتظار...';

  @override
  String get chooseLocation => 'اختر وجهة الوصول';

  @override
  String get phoneRequiredTitle => 'رقم الهاتف مطلوب';

  @override
  String get phoneRequiredBody => 'يرجى إضافة رقم هاتفك لتتمكن من طلب الرحلة';

  @override
  String get enterPhoneNumber => 'أدخل رقم الهاتف';

  @override
  String get chooseCar => 'اختر نوع السيارة';

  @override
  String get car_x => 'اقتصادي';

  @override
  String get car_xl => 'عائلي';

  @override
  String get car_suv => 'دفع رباعي';

  @override
  String get sport_car => 'رياضي';

  @override
  String get estimatedDistance => 'المسافة التقريبية';

  @override
  String get estimatedTime => 'الوقت المتوقع';

  @override
  String get estimatedPrice => 'السعر التقريبي';

  @override
  String get requestRide => 'اطلب RÊGA الآن';

  @override
  String get biddingTitle => 'نظام المزايدة';

  @override
  String get proposedFare => 'سعرك المقترح';

  @override
  String get confirmBid => 'تأكيد السعر';

  @override
  String get driverBids => 'عروض السائقين';

  @override
  String get noBidsYet => 'في انتظار عروض السائقين...';

  @override
  String get bidAccepted => 'تم قبول العرض';

  @override
  String get tripChatTitle => 'محادثة الرحلة';

  @override
  String get typeMessage => 'اكتب رسالة...';

  @override
  String get paymentTitle => 'طريقة الدفع';

  @override
  String get paymentCash => 'نقداً';

  @override
  String get paymentWallet => 'المحفظة';

  @override
  String get paymentShamCash => 'شام كاش';

  @override
  String get paymentZainCash => 'زين كاش';

  @override
  String get paymentSuccess => 'تم تحديث تفاصيل الدفع بنجاح';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsChangePhoto => 'تغيير صورة الملف الشخصي';

  @override
  String get settingsSaveProfile => 'حفظ الملف الشخصي';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get noRideHistory => 'لا توجد رحلات سابقة بعد';

  @override
  String get rideStatus => 'الحالة';

  @override
  String get selectLanguageTitle => 'اختر اللغة';

  @override
  String get tripCompleted => 'رحلة مكتملة';

  @override
  String get tripCancelled => 'ملغية';

  @override
  String get savePhone => 'حفظ ومتابعة';

  @override
  String get errorNotRider => 'هذا الحساب غير مسجل';

  @override
  String get forgotPass => 'نسيت كلمة المرور؟';

  @override
  String get emailResetSent =>
      'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get errorNot => 'المستخدم غير موجود في القائمة';

  @override
  String get cancelRide => 'إلغاء الطلب';

  @override
  String get confirmPayment => 'تأكيد الدفع';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get wallet => 'المحفظة';

  @override
  String get currentBalance => 'الرصيد الحالي';

  @override
  String get topUpWallet => 'تعبئة الرصيد';

  @override
  String get recentTransactions => 'العمليات الأخيرة';

  @override
  String get newMessage => 'رسالة جديدة';

  @override
  String get rateDriver => 'تقييم السائق';

  @override
  String get submitFeedback => 'إرسال التقييم';

  @override
  String get paymentWaiting => 'في انتظار الدفع...';

  @override
  String get driverArrived => 'وصل السائق';

  @override
  String get tripStartedState => 'بدأت الرحلة';

  @override
  String get rideCancelled => 'تم إلغاء الرحلة';

  @override
  String get phoneAlreadyExists => 'رقم الهاتف هذا مسجل مسبقاً في حساب آخر';

  @override
  String get noInternet => 'لا يوجد اتصال بالإنترنت!';

  @override
  String get supportCenter => 'مركز الدعم';

  @override
  String get howCanWeHelp => 'كيف يمكننا مساعدتك اليوم؟';

  @override
  String get emailSupport => 'الدعم عبر البريد الإلكتروني';

  @override
  String get phoneSupport => 'اتصل بنا';

  @override
  String get liveChat => 'محادثة مباشرة';

  @override
  String get callUs => 'اتصل بنا';

  @override
  String get no_messages => 'لا توجد رسائل حتى الآن.';

  @override
  String get driver => 'السائق';

  @override
  String get type_message => 'اكتب رسالة...';

  @override
  String get available247 => 'متاح 24/7 طوال الأسبوع';

  @override
  String get selectCarFirst => 'يرجى اختيار نوع السيارة أولاً';

  @override
  String get savedPlaces => 'الأماكن المحفوظة';

  @override
  String get otherPlaces => 'أماكن أخرى';

  @override
  String get work => 'العمل';

  @override
  String get select_method => 'اختر وسيلة الشحن';

  @override
  String get zain_cash => 'زين كاش';

  @override
  String get err_send_failed => 'فشل إرسال الرسالة، حاول مجدداً';

  @override
  String get credit_card => 'بطاقة ائتمان';

  @override
  String processing_payment(String method) {
    return 'جاري الاتصال بـ $method...';
  }

  @override
  String get driverOffers => 'عروض السائقين';

  @override
  String get accept => 'قبول';

  @override
  String get waitingForBids => 'بانتظار عروض السائقين...';
}
