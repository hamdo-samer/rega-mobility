import 'package:flutter/widgets.dart';

const supportedAdminLocales = ['en', 'ar', 'tr'];

final ValueNotifier<String> adminLocaleNotifier = ValueNotifier<String>('ar');

const Map<String, Map<String, String>> adminTranslations = {
  'en': {
    'dashboard': 'Dashboard',
    'riders': 'Riders',
    'drivers': 'Drivers',
    'rides': 'Rides',
    'liveDrivers': 'Live Drivers',
    'driverDocuments': 'Driver Docs',
    'finance': 'Finance',
    'support': 'Support',
    'auditLogs': 'Audit Logs',
    'settings': 'Settings',
    'signOut': 'Sign out',
    'console': 'REGA Admin',
    'Sign in again': 'Sign in again',
    'Sign Out': 'Sign Out',
    'REGA Admin': 'REGA Admin',
    'Sign in with an authorized admin account.':
        'Sign in with an authorized admin account.',
    'Email': 'Email',
    'Password': 'Password',
    'Sign In': 'Sign In',
    'Unable to sign in.': 'Unable to sign in.',
    'Access not enabled': 'Access not enabled',
    'accessDeniedMessage':
        'Signed in as {email}.\nAsk an owner to grant admin Custom Claims with setAdminRole, then sign in again.',
    'Initializing admin console...': 'Initializing admin console...',
    'Checking admin access...': 'Checking admin access...',
    'No records found.': 'No records found.',
    'Loading data...': 'Loading data...',
    'Loading dashboard...': 'Loading dashboard...',
    'Unable to read data': 'Unable to read data',
    'Firebase rejected or failed a read operation.':
        'Firebase rejected or failed a read operation.',
    'Path: {path}': 'Path: {path}',
    'readErrorHelp':
        'Check that the signed-in user has admin Custom Claims and that Realtime Database rules allow admin reads.',
    'This will remove:\n{path}': 'This will remove:\n{path}',
    '{title} export': '{title} export',
    'Cancel': 'Cancel',
    'Delete': 'Delete',
    'Close': 'Close',
    'Save': 'Save',
    'Details': 'Details',
    'Export JSON': 'Export JSON',
    'Name': 'Name',
    'Phone': 'Phone',
    'UID': 'UID',
    'Actions': 'Actions',
    'Status': 'Status',
    'Rider': 'Rider',
    'Driver': 'Driver',
    'Fare': 'Fare',
    'Pickup': 'Pickup',
    'Dropoff': 'Dropoff',
    'Car': 'Car',
    'Account': 'Account',
    'Ride Status': 'Ride Status',
    'Earnings': 'Earnings',
    'Requested Data': 'Requested Data',
    'Driver UID': 'Driver UID',
    'Geohash': 'Geohash',
    'Latitude': 'Latitude',
    'Longitude': 'Longitude',
    'Document Type': 'Document Type',
    'Document': 'Document',
    'Type': 'Type',
    'Storage Path': 'Storage Path',
    'User': 'User',
    'Request': 'Request',
    'Amount': 'Amount',
    'Chat ID': 'Chat ID',
    'Time': 'Time',
    'Actor': 'Actor',
    'Action': 'Action',
    'Target': 'Target',
    'Riders': 'Riders',
    'Drivers': 'Drivers',
    'Live Drivers': 'Live Drivers',
    'Active Rides': 'Active Rides',
    'Completed Rides': 'Completed Rides',
    'Completed Fare': 'Completed Fare',
    'Driver Earnings': 'Driver Earnings',
    'Support / Withdrawals': 'Support / Withdrawals',
    'Recent Rides': 'Recent Rides',
    'Operations Overview': 'Operations Overview',
    'Live summary from Firebase Realtime Database.':
        'Live summary from Firebase Realtime Database.',
    'Manage driver accounts, ride status, and earnings.':
        'Manage driver accounts, ride status, and earnings.',
    'View and manage rider profiles.': 'View and manage rider profiles.',
    'Monitor and control ride lifecycle data.':
        'Monitor and control ride lifecycle data.',
    'Monitor and control ride requests across both apps.':
        'Monitor and control ride requests across both apps.',
    'Drivers currently publishing their live location.':
        'Drivers currently publishing their live location.',
    'Drivers currently published in GeoFire liveDrivers.':
        'Drivers currently published in GeoFire liveDrivers.',
    'Review uploaded driver verification documents.':
        'Review uploaded driver verification documents.',
    'Wallet deposits, withdrawals, and payout operations.':
        'Wallet deposits, withdrawals, and payout operations.',
    'Wallet deposits, withdrawal requests, and driver earnings.':
        'Wallet deposits, withdrawal requests, and driver earnings.',
    'Deposit Requests': 'Deposit Requests',
    'Withdrawal Requests': 'Withdrawal Requests',
    'Read support chat metadata and close cases.':
        'Read support chat metadata and close cases.',
    'Immutable admin activity written by Cloud Functions.':
        'Immutable admin activity written by Cloud Functions.',
    'Admin setup checklist and Firebase path reference.':
        'Admin setup checklist and Firebase path reference.',
    'Admin setup checklist and Firebase paths used by this console.':
        'Admin setup checklist and Firebase paths used by this console.',
    'Payout Requests': 'Payout Requests',
    'Wallet Deposit Requests': 'Wallet Deposit Requests',
    'Required Firebase access': 'Required Firebase access',
    'Firebase paths': 'Firebase paths',
    'View driver': 'View driver',
    'Approve driver': 'Approve driver',
    'Reject driver': 'Reject driver',
    'Set waiting': 'Set waiting',
    'Set offline': 'Set offline',
    'Edit earnings': 'Edit earnings',
    'Approve update': 'Approve update',
    'Reject update': 'Reject update',
    'Approve profile update': 'Approve profile update',
    'Reject profile update': 'Reject profile update',
    'View profile': 'View profile',
    'Delete rider record': 'Delete rider record',
    'View ride': 'View ride',
    'Change status': 'Change status',
    'Delete ride': 'Delete ride',
    'Remove live location': 'Remove live location',
    'Preview image': 'Preview image',
    'Approve documents': 'Approve documents',
    'Reject documents': 'Reject documents',
    'Approve': 'Approve',
    'Reject': 'Reject',
    'View chat': 'View chat',
    'Close case': 'Close case',
    'Delete rider record?': 'Delete rider record?',
    'Delete ride request?': 'Delete ride request?',
    'Remove this driver from liveDrivers?':
        'Remove this driver from liveDrivers?',
    'Document preview': 'Document preview',
    'No image URL is stored for this document.':
        'No image URL is stored for this document.',
    'Rejected from admin panel': 'Rejected from admin panel',
    'Approved from admin panel': 'Approved from admin panel',
    'countRiders': '{count} riders',
    'countDrivers': '{count} drivers',
    'countPendingProfileUpdates': '{count} pending profile updates',
    'countRideRequests': '{count} ride requests',
    'countLiveDrivers': '{count} live drivers',
    'countDocumentRecords': '{count} document records',
    'countSupportChats': '{count} support chats',
    'countLogEntries': '{count} log entries',
    'driverDialogTitle': 'Driver {id}',
    'riderDialogTitle': 'Rider {id}',
    'rideDialogTitle': 'Ride {id}',
    'supportDialogTitle': 'Support chat {id}',
    'new': 'new',
    'waiting': 'waiting',
    'accepted': 'accepted',
    'arrived': 'arrived',
    'ontrip': 'ontrip',
    'ended': 'ended',
    'cancelled': 'cancelled',
    'timeout': 'timeout',
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
    'closed': 'closed',
    'empty': 'empty',
    'settingsChecklist':
        '1. Create admin users in Firebase Authentication.\n'
        '2. Use setAdminRole to grant Custom Claims for owner, operations, finance, or support.\n'
        '3. Sign out and sign in again after claims are granted.\n'
        '4. Keep database.rules.json, storage.rules, and functions deployed together.\n'
        '5. Enable App Check for production and register debug tokens only for development.',
  },
  'ar': {
    'dashboard': 'لوحة التحكم',
    'riders': 'الركاب',
    'drivers': 'السائقون',
    'rides': 'الرحلات',
    'liveDrivers': 'السائقون المباشرون',
    'driverDocuments': 'وثائق السائقين',
    'finance': 'المالية',
    'support': 'الدعم',
    'auditLogs': 'سجل التدقيق',
    'settings': 'الإعدادات',
    'signOut': 'تسجيل الخروج',
    'console': 'إدارة ريغا',
    'Sign in again': 'سجل الدخول مرة أخرى',
    'Sign Out': 'تسجيل الخروج',
    'REGA Admin': 'إدارة ريغا',
    'Sign in with an authorized admin account.':
        'سجل الدخول بحساب إداري مصرح له.',
    'Email': 'البريد الإلكتروني',
    'Password': 'كلمة المرور',
    'Sign In': 'تسجيل الدخول',
    'Unable to sign in.': 'تعذر تسجيل الدخول.',
    'Access not enabled': 'الوصول غير مفعل',
    'accessDeniedMessage':
        'تم تسجيل الدخول باسم {email}.\nاطلب من مالك النظام منح صلاحيات الأدمن عبر setAdminRole ثم سجل الدخول مرة أخرى.',
    'Initializing admin console...': 'جاري تهيئة لوحة الإدارة...',
    'Checking admin access...': 'جاري التحقق من صلاحيات الأدمن...',
    'No records found.': 'لا توجد سجلات.',
    'Loading data...': 'جاري تحميل البيانات...',
    'Loading dashboard...': 'جاري تحميل لوحة التحكم...',
    'Unable to read data': 'تعذرت قراءة البيانات',
    'Firebase rejected or failed a read operation.':
        'رفض Firebase عملية القراءة أو فشلت العملية.',
    'Path: {path}': 'المسار: {path}',
    'readErrorHelp':
        'تأكد أن المستخدم يملك Custom Claims للأدمن وأن قواعد Realtime Database تسمح بقراءة الأدمن.',
    'This will remove:\n{path}': 'سيتم حذف:\n{path}',
    '{title} export': 'تصدير {title}',
    'Cancel': 'إلغاء',
    'Delete': 'حذف',
    'Close': 'إغلاق',
    'Save': 'حفظ',
    'Details': 'التفاصيل',
    'Export JSON': 'تصدير JSON',
    'Name': 'الاسم',
    'Phone': 'الهاتف',
    'UID': 'المعرف',
    'Actions': 'الإجراءات',
    'Status': 'الحالة',
    'Rider': 'الراكب',
    'Driver': 'السائق',
    'Fare': 'الأجرة',
    'Pickup': 'الانطلاق',
    'Dropoff': 'الوجهة',
    'Car': 'السيارة',
    'Account': 'الحساب',
    'Ride Status': 'حالة الرحلة',
    'Earnings': 'الأرباح',
    'Requested Data': 'البيانات المطلوبة',
    'Driver UID': 'معرف السائق',
    'Geohash': 'Geohash',
    'Latitude': 'خط العرض',
    'Longitude': 'خط الطول',
    'Document Type': 'نوع الوثيقة',
    'Document': 'الوثيقة',
    'Type': 'النوع',
    'Storage Path': 'مسار التخزين',
    'User': 'المستخدم',
    'Request': 'الطلب',
    'Amount': 'المبلغ',
    'Chat ID': 'معرف المحادثة',
    'Time': 'الوقت',
    'Actor': 'المنفذ',
    'Action': 'الإجراء',
    'Target': 'الهدف',
    'Riders': 'الركاب',
    'Drivers': 'السائقون',
    'Live Drivers': 'السائقون المباشرون',
    'Active Rides': 'الرحلات النشطة',
    'Completed Rides': 'الرحلات المكتملة',
    'Completed Fare': 'إجمالي الأجرة',
    'Driver Earnings': 'أرباح السائقين',
    'Support / Withdrawals': 'الدعم / السحوبات',
    'Recent Rides': 'أحدث الرحلات',
    'Operations Overview': 'نظرة عامة على التشغيل',
    'Live summary from Firebase Realtime Database.':
        'ملخص مباشر من Firebase Realtime Database.',
    'Manage driver accounts, ride status, and earnings.':
        'إدارة حسابات السائقين وحالة الرحلات والأرباح.',
    'View and manage rider profiles.': 'عرض وإدارة حسابات الركاب.',
    'Monitor and control ride lifecycle data.':
        'متابعة وإدارة دورة حياة الرحلات.',
    'Monitor and control ride requests across both apps.':
        'متابعة وإدارة طلبات الرحلات في تطبيقي الراكب والسائق.',
    'Drivers currently publishing their live location.':
        'السائقون الذين ينشرون مواقعهم المباشرة حالياً.',
    'Drivers currently published in GeoFire liveDrivers.':
        'السائقون المنشورون حالياً في GeoFire liveDrivers.',
    'Review uploaded driver verification documents.':
        'مراجعة وثائق تحقق السائقين المرفوعة.',
    'Wallet deposits, withdrawals, and payout operations.':
        'عمليات إيداع المحفظة والسحب والمدفوعات.',
    'Wallet deposits, withdrawal requests, and driver earnings.':
        'إيداعات المحفظة وطلبات السحب وأرباح السائقين.',
    'Deposit Requests': 'طلبات الإيداع',
    'Withdrawal Requests': 'طلبات السحب',
    'Read support chat metadata and close cases.':
        'قراءة بيانات محادثات الدعم وإغلاق الحالات.',
    'Immutable admin activity written by Cloud Functions.':
        'سجل ثابت لعمليات الأدمن يكتب عبر Cloud Functions.',
    'Admin setup checklist and Firebase path reference.':
        'قائمة إعداد الأدمن ومرجع مسارات Firebase.',
    'Admin setup checklist and Firebase paths used by this console.':
        'قائمة إعداد الأدمن ومسارات Firebase المستخدمة في هذه اللوحة.',
    'Payout Requests': 'طلبات الدفع للسائقين',
    'Wallet Deposit Requests': 'طلبات إيداع المحفظة',
    'Required Firebase access': 'صلاحيات Firebase المطلوبة',
    'Firebase paths': 'مسارات Firebase',
    'View driver': 'عرض السائق',
    'Approve driver': 'قبول السائق',
    'Reject driver': 'رفض السائق',
    'Set waiting': 'تعيين بانتظار الرحلات',
    'Set offline': 'تعيين غير متصل',
    'Edit earnings': 'تعديل الأرباح',
    'Approve update': 'قبول التحديث',
    'Reject update': 'رفض التحديث',
    'Approve profile update': 'قبول تحديث الملف',
    'Reject profile update': 'رفض تحديث الملف',
    'View profile': 'عرض الملف',
    'Delete rider record': 'حذف سجل الراكب',
    'View ride': 'عرض الرحلة',
    'Change status': 'تغيير الحالة',
    'Delete ride': 'حذف الرحلة',
    'Remove live location': 'إزالة الموقع المباشر',
    'Preview image': 'معاينة الصورة',
    'Approve documents': 'قبول الوثائق',
    'Reject documents': 'رفض الوثائق',
    'Approve': 'قبول',
    'Reject': 'رفض',
    'View chat': 'عرض المحادثة',
    'Close case': 'إغلاق الحالة',
    'Delete rider record?': 'هل تريد حذف سجل الراكب؟',
    'Delete ride request?': 'هل تريد حذف طلب الرحلة؟',
    'Remove this driver from liveDrivers?':
        'هل تريد إزالة هذا السائق من السائقين المباشرين؟',
    'Document preview': 'معاينة الوثيقة',
    'No image URL is stored for this document.':
        'لا يوجد رابط صورة محفوظ لهذه الوثيقة.',
    'Rejected from admin panel': 'تم الرفض من لوحة الإدارة',
    'Approved from admin panel': 'تم القبول من لوحة الإدارة',
    'countRiders': '{count} راكب',
    'countDrivers': '{count} سائق',
    'countPendingProfileUpdates': '{count} طلب تحديث بيانات',
    'countRideRequests': '{count} طلب رحلة',
    'countLiveDrivers': '{count} سائق مباشر',
    'countDocumentRecords': '{count} سجل وثيقة',
    'countSupportChats': '{count} محادثة دعم',
    'countLogEntries': '{count} سجل',
    'driverDialogTitle': 'السائق {id}',
    'riderDialogTitle': 'الراكب {id}',
    'rideDialogTitle': 'الرحلة {id}',
    'supportDialogTitle': 'محادثة الدعم {id}',
    'new': 'جديد',
    'waiting': 'بانتظار',
    'accepted': 'مقبولة',
    'arrived': 'وصل',
    'ontrip': 'قيد الرحلة',
    'ended': 'منتهية',
    'cancelled': 'ملغاة',
    'timeout': 'انتهى الوقت',
    'pending': 'قيد المراجعة',
    'approved': 'مقبول',
    'rejected': 'مرفوض',
    'closed': 'مغلقة',
    'empty': 'فارغ',
    'settingsChecklist':
        '1. أنشئ حسابات الأدمن في Firebase Authentication.\n'
        '2. استخدم setAdminRole لمنح Custom Claims لدور owner أو operations أو finance أو support.\n'
        '3. سجل الخروج ثم سجل الدخول مرة أخرى بعد منح الصلاحيات.\n'
        '4. انشر database.rules.json وstorage.rules وfunctions معاً.\n'
        '5. فعّل App Check للإنتاج وسجل Debug tokens للتطوير فقط.',
  },
  'tr': {
    'dashboard': 'Panel',
    'riders': 'Yolcular',
    'drivers': 'Sürücüler',
    'rides': 'Yolculuklar',
    'liveDrivers': 'Canlı Sürücüler',
    'driverDocuments': 'Sürücü Belgeleri',
    'finance': 'Finans',
    'support': 'Destek',
    'auditLogs': 'Denetim Kayıtları',
    'settings': 'Ayarlar',
    'signOut': 'Çıkış yap',
    'console': 'REGA Yönetim',
    'Sign in again': 'Tekrar giriş yap',
    'Sign Out': 'Çıkış yap',
    'REGA Admin': 'REGA Yönetim',
    'Sign in with an authorized admin account.':
        'Yetkili bir yönetici hesabıyla giriş yapın.',
    'Email': 'E-posta',
    'Password': 'Şifre',
    'Sign In': 'Giriş yap',
    'Unable to sign in.': 'Giriş yapılamadı.',
    'Access not enabled': 'Erişim etkin değil',
    'accessDeniedMessage':
        '{email} hesabıyla giriş yapıldı.\nBir owner kullanıcısından setAdminRole ile yönetici Custom Claims vermesini isteyin, sonra tekrar giriş yapın.',
    'Initializing admin console...': 'Yönetim paneli hazırlanıyor...',
    'Checking admin access...': 'Yönetici erişimi kontrol ediliyor...',
    'No records found.': 'Kayıt bulunamadı.',
    'Loading data...': 'Veriler yükleniyor...',
    'Loading dashboard...': 'Panel yükleniyor...',
    'Unable to read data': 'Veri okunamadı',
    'Firebase rejected or failed a read operation.':
        'Firebase okuma işlemini reddetti veya işlem başarısız oldu.',
    'Path: {path}': 'Yol: {path}',
    'readErrorHelp':
        'Kullanıcının yönetici Custom Claims değerlerine sahip olduğunu ve Realtime Database kurallarının yönetici okumalarına izin verdiğini kontrol edin.',
    'This will remove:\n{path}': 'Şu kayıt silinecek:\n{path}',
    '{title} export': '{title} dışa aktarımı',
    'Cancel': 'İptal',
    'Delete': 'Sil',
    'Close': 'Kapat',
    'Save': 'Kaydet',
    'Details': 'Detaylar',
    'Export JSON': 'JSON dışa aktar',
    'Name': 'Ad',
    'Phone': 'Telefon',
    'UID': 'UID',
    'Actions': 'İşlemler',
    'Status': 'Durum',
    'Rider': 'Yolcu',
    'Driver': 'Sürücü',
    'Fare': 'Ücret',
    'Pickup': 'Alış',
    'Dropoff': 'Varış',
    'Car': 'Araç',
    'Account': 'Hesap',
    'Ride Status': 'Yolculuk durumu',
    'Earnings': 'Kazanç',
    'Requested Data': 'Talep edilen veri',
    'Driver UID': 'Sürücü UID',
    'Geohash': 'Geohash',
    'Latitude': 'Enlem',
    'Longitude': 'Boylam',
    'Document Type': 'Belge türü',
    'Document': 'Belge',
    'Type': 'Tür',
    'Storage Path': 'Depolama yolu',
    'User': 'Kullanıcı',
    'Request': 'Talep',
    'Amount': 'Tutar',
    'Chat ID': 'Sohbet ID',
    'Time': 'Zaman',
    'Actor': 'Yapan',
    'Action': 'İşlem',
    'Target': 'Hedef',
    'Riders': 'Yolcular',
    'Drivers': 'Sürücüler',
    'Live Drivers': 'Canlı Sürücüler',
    'Active Rides': 'Aktif Yolculuklar',
    'Completed Rides': 'Tamamlanan Yolculuklar',
    'Completed Fare': 'Tamamlanan Ücret',
    'Driver Earnings': 'Sürücü Kazançları',
    'Support / Withdrawals': 'Destek / Çekimler',
    'Recent Rides': 'Son Yolculuklar',
    'Operations Overview': 'Operasyon Özeti',
    'Live summary from Firebase Realtime Database.':
        'Firebase Realtime Database üzerinden canlı özet.',
    'Manage driver accounts, ride status, and earnings.':
        'Sürücü hesaplarını, yolculuk durumunu ve kazançları yönetin.',
    'View and manage rider profiles.':
        'Yolcu profillerini görüntüleyin ve yönetin.',
    'Monitor and control ride lifecycle data.':
        'Yolculuk yaşam döngüsü verilerini izleyin ve yönetin.',
    'Monitor and control ride requests across both apps.':
        'Her iki uygulamadaki yolculuk taleplerini izleyin ve yönetin.',
    'Drivers currently publishing their live location.':
        'Canlı konumlarını yayınlayan sürücüler.',
    'Drivers currently published in GeoFire liveDrivers.':
        'GeoFire liveDrivers içinde yayınlanan canlı sürücüler.',
    'Review uploaded driver verification documents.':
        'Yüklenen sürücü doğrulama belgelerini inceleyin.',
    'Wallet deposits, withdrawals, and payout operations.':
        'Cüzdan yatırma, çekme ve ödeme işlemleri.',
    'Wallet deposits, withdrawal requests, and driver earnings.':
        'Cüzdan yatırmaları, çekim talepleri ve sürücü kazançları.',
    'Deposit Requests': 'Yatırma Talepleri',
    'Withdrawal Requests': 'Çekim Talepleri',
    'Read support chat metadata and close cases.':
        'Destek sohbeti bilgilerini okuyun ve kayıtları kapatın.',
    'Immutable admin activity written by Cloud Functions.':
        'Cloud Functions tarafından yazılan değişmez yönetici etkinliği.',
    'Admin setup checklist and Firebase path reference.':
        'Yönetici kurulum listesi ve Firebase yol referansı.',
    'Admin setup checklist and Firebase paths used by this console.':
        'Bu panelde kullanılan yönetici kurulum listesi ve Firebase yolları.',
    'Payout Requests': 'Ödeme Talepleri',
    'Wallet Deposit Requests': 'Cüzdan Yatırma Talepleri',
    'Required Firebase access': 'Gerekli Firebase erişimi',
    'Firebase paths': 'Firebase yolları',
    'View driver': 'Sürücüyü görüntüle',
    'Approve driver': 'Sürücüyü onayla',
    'Reject driver': 'Sürücüyü reddet',
    'Set waiting': 'Beklemede yap',
    'Set offline': 'Çevrim dışı yap',
    'Edit earnings': 'Kazancı düzenle',
    'Approve update': 'Güncellemeyi onayla',
    'Reject update': 'Güncellemeyi reddet',
    'Approve profile update': 'Profil güncellemesini onayla',
    'Reject profile update': 'Profil güncellemesini reddet',
    'View profile': 'Profili görüntüle',
    'Delete rider record': 'Yolcu kaydını sil',
    'View ride': 'Yolculuğu görüntüle',
    'Change status': 'Durumu değiştir',
    'Delete ride': 'Yolculuğu sil',
    'Remove live location': 'Canlı konumu kaldır',
    'Preview image': 'Görseli önizle',
    'Approve documents': 'Belgeleri onayla',
    'Reject documents': 'Belgeleri reddet',
    'Approve': 'Onayla',
    'Reject': 'Reddet',
    'View chat': 'Sohbeti görüntüle',
    'Close case': 'Kaydı kapat',
    'Delete rider record?': 'Yolcu kaydı silinsin mi?',
    'Delete ride request?': 'Yolculuk talebi silinsin mi?',
    'Remove this driver from liveDrivers?':
        'Bu sürücü canlı sürücülerden kaldırılsın mı?',
    'Document preview': 'Belge önizleme',
    'No image URL is stored for this document.':
        'Bu belge için görsel URL kaydedilmemiş.',
    'Rejected from admin panel': 'Yönetim panelinden reddedildi',
    'Approved from admin panel': 'Yönetim panelinden onaylandı',
    'countRiders': '{count} yolcu',
    'countDrivers': '{count} sürücü',
    'countPendingProfileUpdates': '{count} bekleyen profil güncellemesi',
    'countRideRequests': '{count} yolculuk talebi',
    'countLiveDrivers': '{count} canlı sürücü',
    'countDocumentRecords': '{count} belge kaydı',
    'countSupportChats': '{count} destek sohbeti',
    'countLogEntries': '{count} kayıt',
    'driverDialogTitle': 'Sürücü {id}',
    'riderDialogTitle': 'Yolcu {id}',
    'rideDialogTitle': 'Yolculuk {id}',
    'supportDialogTitle': 'Destek sohbeti {id}',
    'new': 'yeni',
    'waiting': 'beklemede',
    'accepted': 'kabul edildi',
    'arrived': 'ulaştı',
    'ontrip': 'yolculukta',
    'ended': 'bitti',
    'cancelled': 'iptal',
    'timeout': 'zaman aşımı',
    'pending': 'beklemede',
    'approved': 'onaylandı',
    'rejected': 'reddedildi',
    'closed': 'kapalı',
    'empty': 'boş',
    'settingsChecklist':
        '1. Firebase Authentication içinde yönetici kullanıcıları oluşturun.\n'
        '2. owner, operations, finance veya support rolleri için setAdminRole ile Custom Claims verin.\n'
        '3. Claims verildikten sonra çıkış yapıp tekrar giriş yapın.\n'
        '4. database.rules.json, storage.rules ve functions dağıtımlarını birlikte yapın.\n'
        '5. Üretimde App Check etkin olsun; Debug token değerlerini yalnızca geliştirmede kullanın.',
  },
};

String adminText(
  String localeCode,
  String key, {
  Map<String, String> args = const {},
}) {
  var text =
      adminTranslations[localeCode]?[key] ??
      adminTranslations['en']?[key] ??
      key;
  for (final entry in args.entries) {
    text = text.replaceAll('{${entry.key}}', entry.value);
  }
  return text;
}

class AdminLocaleScope extends InheritedWidget {
  const AdminLocaleScope({
    super.key,
    required this.localeCode,
    required super.child,
  });

  final String localeCode;

  static String localeOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AdminLocaleScope>()
            ?.localeCode ??
        'en';
  }

  @override
  bool updateShouldNotify(AdminLocaleScope oldWidget) {
    return oldWidget.localeCode != localeCode;
  }
}

String adminT(
  BuildContext context,
  String key, {
  Map<String, String> args = const {},
}) {
  return adminText(AdminLocaleScope.localeOf(context), key, args: args);
}
