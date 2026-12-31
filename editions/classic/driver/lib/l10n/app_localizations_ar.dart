// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get title => 'إنشاء حساب سائق';

  @override
  String get name => 'الاسم الكامل';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get carModel => 'موديل السيارة';

  @override
  String get carColor => 'لون السيارة';

  @override
  String get carNumber => 'رقم اللوحة';

  @override
  String get carType => 'اختر نوع السيارة';

  @override
  String get signUp => 'تسجيل الحساب';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get loginMsg => 'لديك حساب بالفعل؟ سجل دخولك';

  @override
  String get noAccount => 'أنشئ حساباً';

  @override
  String get forgotPass => 'نسيت كلمة المرور؟';

  @override
  String get errName => 'يجب أن يكون الاسم 6 أحرف على الأقل.';

  @override
  String get errPhone => 'رقم الهاتف غير صحيح.';

  @override
  String get errEmail => 'البريد الإلكتروني غير صحيح.';

  @override
  String get errPass => 'يجب أن تكون كلمة المرور 8 أحرف على الأقل.';

  @override
  String get errCarModel => 'يرجى كتابة موديل السيارة.';

  @override
  String get errCarNumber => 'يرجى كتابة رقم اللوحة.';

  @override
  String get errCarColor => 'يرجى كتابة لون السيارة.';

  @override
  String get errCarType => 'يرجى اختيار نوع السيارة.';

  @override
  String get car_x => 'اقتصادي';

  @override
  String get car_xl => 'عائلي / كبير';

  @override
  String get car_suv => 'دفع رباعي';

  @override
  String get sports => 'رياضية';

  @override
  String get no_internet => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get uploading_docs => 'جاري التحقق من البيانات...';

  @override
  String get pleaseWait => 'يرجى الانتظار...';

  @override
  String get id_card => 'صورة الهوية';

  @override
  String get license => 'رخصة القيادة';

  @override
  String get car_doc => 'أوراق السيارة';

  @override
  String get city => 'المدينة';

  @override
  String get zip_code => 'الرمز البريدي';

  @override
  String get terms_agree => 'أوافق على الشروط والأحكام';

  @override
  String get select_city => 'يرجى اختيار مدينتك';

  @override
  String get upload_id_err => 'يرجى رفع صورة الهوية للمتابعة';

  @override
  String get upload_license_err => 'يرجى رفع صورة الرخصة للمتابعة';

  @override
  String get verification_pending => 'حسابك قيد المراجعة من قبل الإدارة';

  @override
  String get registration_failed => 'فشل التسجيل، يرجى المحاولة مرة أخرى';

  @override
  String get errIdentifier => 'يرجى إدخال البريد الإلكتروني أو رقم الهاتف.';

  @override
  String get errLoginFailed => 'بيانات الدخول غير صحيحة.';

  @override
  String get personal_info => 'البيانات الشخصية';

  @override
  String get car_info => 'بيانات السيارة';

  @override
  String get car_details => 'تفاصيل السيارة';

  @override
  String get verification => 'تم التحقق من الوثائق';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get finish => 'إتمام التسجيل';

  @override
  String get errorRequired => 'يرجى الموافقة على الشروط والأحكام';

  @override
  String get errorNotRider => 'هذا الحساب مسجل كسائق، يرجى استخدامه هنا فقط.';

  @override
  String get errorNotDriver => 'هذا الحساب غير مسجل.';

  @override
  String get errorNotVerified => 'حسابك قيد المراجعة. ستصلك رسالة عند التفعيل.';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get emailResetSent =>
      'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.';

  @override
  String get home => 'الرئيسية';

  @override
  String get earnings => 'الأرباح';

  @override
  String get trips => 'الرحلات';

  @override
  String get profile => 'حسابي';

  @override
  String get go_online => 'اتصال';

  @override
  String get go_offline => 'قطع الاتصال';

  @override
  String get new_trip_request => 'طلب رحلة جديد';

  @override
  String get accept => 'قبول';

  @override
  String get decline => 'رفض';

  @override
  String get pickup_address => 'موقع الانطلاق';

  @override
  String get dropoff_address => 'موقع الوصول';

  @override
  String get waiting_user => 'في انتظار موافقة العميل...';

  @override
  String get send_offer => 'إرسال العرض';

  @override
  String get active_trip => 'الرحلة الحالية';

  @override
  String get no_internet_trip => 'لا يوجد اتصال بالإنترنت';

  @override
  String get payment_received => 'تم استلام المبلغ بنجاح!';

  @override
  String get arrived => 'لقد وصلت';

  @override
  String get start_trip => 'بدء الرحلة';

  @override
  String get end_trip => 'إنهاء الرحلة';

  @override
  String get finish_trip => 'إتمام';

  @override
  String get rider => 'الراكب';

  @override
  String get location => 'الموقع';

  @override
  String get chat => 'المحادثة';

  @override
  String get no_messages => 'لا توجد رسائل حتى الآن.';

  @override
  String get type_message => 'اكتب رسالة...';

  @override
  String get chat_input_hint => 'اكتب رسالة...';

  @override
  String get wallet => 'المحفظة';

  @override
  String get view_wallet => 'عرض تفاصيل المحفظة';

  @override
  String get current_balance => 'الرصيد الحالي';

  @override
  String get total_earnings => 'إجمالي الأرباح';

  @override
  String get trips_today => 'رحلات اليوم';

  @override
  String get earnings_today => 'أرباح اليوم';

  @override
  String get recent_transactions => 'المعاملات الأخيرة';

  @override
  String get no_transactions_yet => 'لا توجد معاملات بعد.';

  @override
  String get no_trips_yet => 'لا توجد رحلات بعد.';

  @override
  String get withdraw_amount_hint => 'أدخل المبلغ (مثال: 50)';

  @override
  String get request_withdrawal => 'طلب سحب';

  @override
  String get insufficient_balance => 'الرصيد غير كافٍ لإتمام العملية';

  @override
  String get withdrawal_success => 'تم إرسال طلب السحب بنجاح';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get logout => 'تسجيل خروج';

  @override
  String get image_updated => 'تم تحديث الصورة بنجاح';

  @override
  String get image_upload_error => 'حدث خطأ أثناء رفع الصورة';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get contact_support => 'اتصل بالدعم الفني';

  @override
  String get support_msg => 'كيف يمكننا مساعدتك اليوم؟';

  @override
  String get support_center => 'مركز الدعم الفني';

  @override
  String get live_chat => 'المحادثة المباشرة';

  @override
  String get call_us => 'اتصال هاتفي';

  @override
  String get email_us => 'إرسال بريد إلكتروني';

  @override
  String get support_desc => 'نحن هنا لمساعدتك على مدار الساعة';

  @override
  String get err_send_failed => 'فشل إرسال الرسالة، حاول مجدداً';

  @override
  String get err_auth_required => 'يرجى تسجيل الدخول أولاً';

  @override
  String get account_info => 'معلومات الحساب';

  @override
  String get email_label => 'البريد الإلكتروني';

  @override
  String get phone_label => 'رقم الهاتف';

  @override
  String get driver_id => 'معرف السائق';

  @override
  String get withdrawal_pending_msg =>
      'تم استلام طلبك، سيتم تحويل المبلغ بعد مراجعة الإدارة وتأكيدها خلال 24 ساعة.';

  @override
  String get deposit_money => 'شحن الرصيد';

  @override
  String get wallet_updated => 'تم إرسال طلب الشحن بنجاح';

  @override
  String get min_amount_error => 'الحد الأدنى للعملية هو 10 دولار';

  @override
  String get deposit_pending_msg =>
      'تم إرسال طلب الشحن، سيتم تحديث رصيدك بعد تأكيد الإدارة.';

  @override
  String get trip_fare => 'أجرة الرحلة';

  @override
  String get app_commission => 'عمولة التطبيق';

  @override
  String get driver_net => 'صافي الربح';

  @override
  String get select_method => 'اختر وسيلة الشحن';

  @override
  String get zain_cash => 'زين كاش / محفظة محلية';

  @override
  String get credit_card => 'بطاقة ائتمان / Stripe';

  @override
  String get fare_details => 'تفاصيل الأجرة';

  @override
  String processing_payment(String method) {
    return 'جاري الاتصال بـ $method...';
  }
}
