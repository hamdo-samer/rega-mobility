// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get login => 'Giriş Yap';

  @override
  String get createAccount => 'Yeni hesap oluştur';

  @override
  String get fullName => 'Ad Soyad';

  @override
  String get phoneNumber => 'Telefon Numarası';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Şifre';

  @override
  String get signUp => 'Kayıt Ol';

  @override
  String get createAccountBtn => 'Hesap Oluştur';

  @override
  String get alreadyHaveAccount =>
      'Zaten hesabınız var mı? Buradan giriş yapın';

  @override
  String get dontHaveAccount => 'Hesabınız yok mu? Buradan kayıt olun';

  @override
  String get errorRequired => 'Tüm alanlar zorunludur';

  @override
  String get errorEmail => 'Geçersiz e-posta formatı';

  @override
  String get errorPassword => 'Şifre en az 8 karakter olmalıdır';

  @override
  String get errorName => 'Ad en az 6 karakter olmalıdır';

  @override
  String get errorPhone =>
      'Geçersiz telefon numarası (05, 7 veya 9 ile başlamalı ve geçerli uzunlukta olmalıdır)';

  @override
  String get googleSignIn => 'Google ile giriş yap';

  @override
  String get errorEmailInUse => 'Bu e-posta zaten kayıtlı.';

  @override
  String get errorInvalidCredential => 'Geçersiz e-posta veya şifre.';

  @override
  String get errorDefault => 'Bir hata oluştu, lütfen tekrar deneyin.';

  @override
  String get errorUserDisabled => 'Bu hesap devre dışı bırakıldı.';

  @override
  String get errorTooManyRequests =>
      'Çok fazla başarısız deneme. Daha sonra tekrar deneyin.';

  @override
  String get errorNetwork => 'İnternet bağlantısı yok.';

  @override
  String get errorLocationServiceDisabled =>
      'Konum servisleri kapalı. Lütfen açın.';

  @override
  String get errorLocationPermissionDenied => 'Konum izni reddedildi.';

  @override
  String get errorLocationPermissionPermanent =>
      'Konum izinleri kalıcı olarak reddedildi. Ayarlardan açın.';

  @override
  String get myLocation => 'Mevcut Konumum';

  @override
  String get whereTo => 'Nereye?';

  @override
  String get loadingAddress => 'Adresiniz yükleniyor...';

  @override
  String get history => 'Geçmiş Yolculuklar';

  @override
  String get logout => 'Çıkış Yap';

  @override
  String get office => 'Ofis';

  @override
  String get home => 'Ev';

  @override
  String get setDropOffLocation => 'Varış Noktası Belirle';

  @override
  String get pickupLocation => 'Alış Noktası';

  @override
  String get searchHere => 'Burada ara...';

  @override
  String get addHomeAddress => 'Ev adresi ekle';

  @override
  String get addWorkAddress => 'İş adresi ekle';

  @override
  String get pleaseWait => 'lütfen bekleyin...';

  @override
  String get chooseLocation => 'Varış Noktası Seç';

  @override
  String get phoneRequiredTitle => 'Telefon Numarası Gerekli';

  @override
  String get phoneRequiredBody =>
      'Yolculuk talebi için lütfen telefon numaranızı ekleyin.';

  @override
  String get enterPhoneNumber => 'Telefon numarası girin';

  @override
  String get chooseCar => 'Araç Tipini Seç';

  @override
  String get car_x => 'Ekonomik';

  @override
  String get car_xl => 'Aile';

  @override
  String get car_suv => 'SUV / 4x4';

  @override
  String get sport_car => 'Spor';

  @override
  String get estimatedDistance => 'Tahmini Mesafe';

  @override
  String get estimatedTime => 'Tahmini Süre';

  @override
  String get estimatedPrice => 'Tahmini Ücret';

  @override
  String get requestRide => 'RÊGA İste';

  @override
  String get biddingTitle => 'Teklif Sistemi';

  @override
  String get proposedFare => 'Önerdiğiniz Ücret';

  @override
  String get confirmBid => 'Fiyatı Onayla';

  @override
  String get driverBids => 'Sürücü Teklifleri';

  @override
  String get noBidsYet => 'Sürücüler bekleniyor...';

  @override
  String get bidAccepted => 'Teklifi Kabul Et';

  @override
  String get tripChatTitle => 'Yolculuk Sohbeti';

  @override
  String get typeMessage => 'Mesaj yazın...';

  @override
  String get paymentTitle => 'Ödeme Yöntemi';

  @override
  String get paymentCash => 'Nakit';

  @override
  String get paymentWallet => 'Cüzdan';

  @override
  String get paymentShamCash => 'ShamCash';

  @override
  String get paymentZainCash => 'ZainCash';

  @override
  String get paymentSuccess => 'Ödeme bilgileri başarıyla güncellendi';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsChangePhoto => 'Profil fotoğrafını değiştir';

  @override
  String get settingsSaveProfile => 'Profili kaydet';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageArabic => 'Arapça';

  @override
  String get settingsLanguageEnglish => 'İngilizce';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get profileUpdated => 'Profil başarıyla güncellendi';

  @override
  String get noRideHistory => 'Henüz geçmiş yolculuk yok';

  @override
  String get rideStatus => 'Durum';

  @override
  String get selectLanguageTitle => 'Dil seçin';

  @override
  String get tripCompleted => 'Tamamlandı';

  @override
  String get tripCancelled => 'İptal Edildi';

  @override
  String get savePhone => 'Kaydet ve Devam Et';

  @override
  String get errorNotRider => 'Bu hesap kayıtlı değil.';

  @override
  String get forgotPass => 'Şifremi Unuttum?';

  @override
  String get emailResetSent =>
      'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.';

  @override
  String get next => 'İleri';

  @override
  String get back => 'Geri';

  @override
  String get errorNot => 'Kullanıcı listesinde değil.';

  @override
  String get cancelRide => 'Cancel Ride';

  @override
  String get confirmPayment => 'Ödemeyi Onayla';

  @override
  String get paymentMethod => 'Ödeme Yöntemi';

  @override
  String get wallet => 'Cüzdan';

  @override
  String get currentBalance => 'Mevcut Bakiye';

  @override
  String get topUpWallet => 'Bakiye Yükle';

  @override
  String get recentTransactions => 'Son İşlemler';

  @override
  String get newMessage => 'Yeni mesaj';

  @override
  String get rateDriver => 'Sürücüyü değerlendir';

  @override
  String get submitFeedback => 'Geri bildirim gönder';

  @override
  String get paymentWaiting => 'Ödeme bekleniyor...';

  @override
  String get driverArrived => 'Sürücü geldi';

  @override
  String get tripStartedState => 'Yolculuk başladı';

  @override
  String get rideCancelled => 'Yolculuk İptal Edildi';

  @override
  String get phoneAlreadyExists =>
      'Bu telefon numarası zaten başka bir hesapta kayıtlı';

  @override
  String get noInternet => 'İnternet Bağlantısı Yok!';

  @override
  String get supportCenter => 'Destek Merkezi';

  @override
  String get howCanWeHelp => 'Bugün size nasıl yardımcı olabiliriz?';

  @override
  String get emailSupport => 'E-posta Desteği';

  @override
  String get phoneSupport => 'Bizi Arayın';

  @override
  String get liveChat => 'Canlı Sohbet';

  @override
  String get callUs => 'Bizi Arayın';

  @override
  String get no_messages => 'Henüz mesaj yok.';

  @override
  String get driver => 'Sürücü';

  @override
  String get type_message => 'Bir mesaj yazın...';

  @override
  String get available247 => '7/24 Hizmetinizde';

  @override
  String get selectCarFirst => 'Lütfen önce bir araç seçin';

  @override
  String get savedPlaces => 'Kayıtlı Yerler';

  @override
  String get otherPlaces => 'Diğer yerler';

  @override
  String get work => 'İş';

  @override
  String get select_method => 'Yükleme Yöntemini Seçin';

  @override
  String get zain_cash => 'ZainCash';

  @override
  String get err_send_failed => 'Message failed to send, try again';

  @override
  String get credit_card => 'Kredi Kartı';

  @override
  String processing_payment(String method) {
    return '$method ile bağlanti kuruluyor...';
  }

  @override
  String get driverOffers => 'Sürücü Teklifleri';

  @override
  String get accept => 'Kabul Et';

  @override
  String get waitingForBids => 'Sürücü teklifleri bekleniyor...';
}
