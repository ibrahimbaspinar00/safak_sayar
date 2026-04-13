class CommonStrings {
  const CommonStrings._();

  static const String unknown = 'Bilinmiyor';
  static const String cancel = 'Vazgeç';
  static const String delete = 'Sil';
  static const String retry = 'Tekrar dene';
  static const String continueWithEmptyData = 'Boş veriyle devam et';
}

class NavigationStrings {
  const NavigationStrings._();

  static const String home = 'Ana Sayfa';
  static const String profile = 'Bilgilerim';
  static const String notes = 'Notlar';
  static const String settings = 'Ayarlar';
}

class MainStrings {
  const MainStrings._();

  static const String loadingSuffix = 'hazırlanıyor...';
  static const String recoveryTitle = 'Veri kurtarma modu';
}

class HomeStrings {
  const HomeStrings._();

  static const String emptyHeaderSubtitle =
      'Bilgilerini ekleyerek sayacı başlatabilirsin.';
  static const String starterPlanTitle = 'Başlangıç kontrol listesi';
  static const String starterPlanSubtitle =
      'Panelin hazır olması için bu üç adımı tamamla.';
  static const String checklistProfile = 'Profil bilgilerini eksiksiz gir';
  static const String checklistDates = 'Teslim ve terhis tarihlerini doğrula';
  static const String checklistFirstNote = 'İlk notunu ekleyerek süreci kaydet';
  static const String dailyMotivation = 'Günlük motivasyon';
  static const String dashboardTitle = 'Şafak Paneli';
  static const String dashboardSubtitleSuffix = 'için güncel durum';
  static const String quickStatsTitle = 'Hızlı istatistikler';
  static const String quickStatsSubtitle = 'Kritik rakamları tek ekranda gör.';
  static const String remainingDays = 'Kalan Gün';
  static const String elapsedDays = 'Geçen Gün';
  static const String totalDays = 'Toplam Gün';
  static const String militaryInfoTitle = 'Askerlik bilgileri';
  static const String militaryInfoSubtitle =
      'Tarih, birlik ve görev bilgilerini düzenli takip et.';
  static const String deliveryDate = 'Teslim Tarihi';
  static const String dischargeDate = 'Terhis Tarihi';
  static const String hometown = 'Memleket';
  static const String dutyCity = 'Görev Şehri';
  static const String unitName = 'Birlik Adı';
  static const String shortNoteTitle = 'Kısa not';
}

class EmptyStateStrings {
  const EmptyStateStrings._();

  static const String welcomeTitle = 'Hoş geldin';
  static const String welcomeBody =
      'Uygulama otomatik örnek veri yüklemez. Şafak takibini başlatmak için kendi bilgilerini gir.';
  static const String enterProfile = 'Bilgilerimi gir';
}

class NotesStrings {
  const NotesStrings._();

  static const String pageSubtitle =
      'Askerlik sürecindeki planlarını ve notlarını kaydet.';
  static const String quickAddTitle = 'Hızlı not ekle';
  static const String hint = 'Bugün aklında kalanları yaz...';
  static const String addButton = 'Notu ekle';
  static const String totalNotes = 'Toplam not';
  static const String latestRecord = 'Son kayıt';
  static const String emptyTitle = 'Henüz not yok';
  static const String emptyBody =
      'İlk notunu ekleyerek bu alanı doldurabilirsin.';
  static const String deleteConfirmTitle = 'Not silinsin mi?';
  static const String deleteConfirmBody = 'Bu not kalıcı olarak silinecek.';
  static const String emptyNoteError = 'Boş not ekleyemezsin.';
  static const String saveErrorFallback = 'Not kaydedilirken bir sorun oluştu.';
  static const String deleteErrorFallback = 'Not silinirken bir sorun oluştu.';
  static const String deleteTooltip = 'Notu sil';
}

class SettingsStrings {
  const SettingsStrings._();

  static const String pageSubtitle = 'Tema ve verilerini güvenle yönet.';
  static const String appearanceTitle = 'Görünüm';
  static const String appearanceSubtitle =
      'Tema seçimini kaydedebilir veya sistem ayarını kullanabilirsin.';
  static const String dataOpsTitle = 'Veri işlemleri';
  static const String dataOpsSubtitle =
      'İsteğe bağlı demo veri yükleyebilir veya tüm verileri temizleyebilirsin.';
  static const String dataOpsSubtitleRelease =
      'Bu bölümden uygulama verilerini güvenli şekilde temizleyebilirsin.';
  static const String demoTitle = 'İsteğe bağlı demo veri';
  static const String demoSubtitle =
      'Sadece deneme amacıyla örnek profil ve notlar yükler.';
  static const String demoAction = 'Yükle';
  static const String resetTitle = 'Tüm verileri sıfırla';
  static const String resetSubtitle =
      'Profil, notlar ve tema seçimleri temizlenir.';
  static const String resetAction = 'Sıfırla';
  static const String appInfoTitle = 'Uygulama bilgisi';
  static const String cloudSyncTitle = 'Bulut yedekleme';
  static const String legalTitle = 'Yasal';
  static const String cloudSyncConnecting = 'Bağlanıyor';
  static const String cloudSyncConnected = 'Bulut bağlı';
  static const String cloudSyncSynced = 'Senkronize edildi';
  static const String cloudSyncInactive = 'Yerel mod';
  static const String cloudSyncError = 'Bağlantı hatası';
  static const String cloudSyncUserPrefix = 'Kimlik';
  static const String cloudSyncLastSyncPrefix = 'Son senkronizasyon';
  static const String accountTitle = 'Hesap';
  static const String accountSubtitleSignedOut =
      'Bulut yedekleme için giriş yap.';
  static const String accountSubtitleSignedIn =
      'Hesap bilgilerini ve oturumunu yönet.';
  static const String signInAction = 'Giriş yap';
  static const String signOutAction = 'Çıkış yap';
  static const String deleteAccountAction = 'Hesabı sil';
  static const String deleteAccountTitle = 'Hesap silme';
  static const String deleteAccountSubtitle =
      'Hesap ve ilişkili bulut verilerin kalıcı olarak silinir.';
  static const String deleteAccountDialogTitle = 'Hesap silinsin mi?';
  static const String deleteAccountDialogBody =
      'Bu işlem geri alınamaz. Hesap kalıcı olarak silinecek ve bulut verilerin kaldırılmaya çalışılacak.';
  static const String deleteAccountDialogConfirm = 'Evet, hesabı sil';
  static const String deleteAccountSuccess = 'Hesap başarıyla silindi.';
  static const String deleteAccountErrorFallback =
      'Hesap silinirken bir sorun oluştu.';
  static const String privacyPolicyTitle = 'Gizlilik politikası';
  static const String privacyPolicySubtitle =
      'Veri toplama ve işleme politikalarını görüntüle.';
  static const String privacyPolicyAction = 'Aç';
  static const String privacyPolicyOpenError =
      'Gizlilik politikası bağlantısı açılamadı.';
  static const String themeSaveError = 'Tema kaydedilirken bir sorun oluştu.';
  static const String resetDialogTitle = 'Veriler sıfırlansın mı?';
  static const String resetDialogBody =
      'Profil bilgileri, notlar ve tema seçimi silinecek. Bu işlem geri alınamaz.';
  static const String resetDialogConfirm = 'Evet, sıfırla';
  static const String resetErrorFallback =
      'Veriler sıfırlanırken bir sorun oluştu.';
  static const String resetSuccess = 'Tüm veriler sıfırlandı.';
  static const String demoDialogTitle = 'Örnek veriler yüklensin mi?';
  static const String demoDialogBody =
      'Bu işlem yalnızca deneme amaçlıdır. Mevcut profil ve notlar örnek verilerle değiştirilecek.';
  static const String demoErrorFallback =
      'Örnek veriler yüklenirken bir sorun oluştu.';
  static const String demoSuccess = 'Örnek veriler yüklendi.';
  static const String versionPrefix = 'Sürüm';
}

class ProfileStrings {
  const ProfileStrings._();

  static const String pageSubtitle =
      'Kişisel ve askerlik bilgilerini güncel tut.';
  static const String requiredField = 'Bu alan boş bırakılamaz.';
  static const String pickDeliveryDateHelp = 'Teslim tarihini seç';
  static const String pickDischargeDateHelp = 'Terhis tarihini seç';
  static const String dateCancel = 'İptal';
  static const String dateConfirm = 'Seç';
  static const String missingDates = 'Lütfen teslim ve terhis tarihlerini seç.';
  static const String invalidDateRange =
      'Terhis tarihi, teslim tarihinden önce olamaz.';
  static const String saveErrorFallback =
      'Bilgiler kaydedilirken bir sorun oluştu.';
  static const String saveSuccess = 'Bilgiler başarıyla kaydedildi.';
  static const String calendarSummaryTitle = 'Takvim özeti';
  static const String calendarSummarySubtitle = 'Tarihlerin sayaç etkisi';
  static const String personalInfoTitle = 'Kişisel bilgiler';
  static const String personalInfoSubtitle =
      'Panelde görünecek temel bilgileri düzenle.';
  static const String fullName = 'Ad Soyad';
  static const String hometown = 'Memleket';
  static const String dutyCity = 'Askerlik Yapılan Şehir';
  static const String unitName = 'Birlik Adı';
  static const String militaryScheduleTitle = 'Askerlik takvimi';
  static const String militaryScheduleSubtitle =
      'Sayaç hesaplaması için tarihleri seç.';
  static const String deliveryDate = 'Teslim Tarihi';
  static const String dischargeDate = 'Terhis Tarihi';
  static const String extraNoteTitle = 'Ek not';
  static const String extraNoteSubtitle =
      'İstersen kısa bir not ekleyebilirsin.';
  static const String extraNoteLabel = 'Kısa Not (Opsiyonel)';
  static const String datePlaceholder = 'Tarih seç';
  static const String saveButton = 'Bilgileri kaydet';
  static const String savingButton = 'Kaydediliyor...';
  static const String accountCardTitle = 'Hesap durumu';
  static const String signedInLabel = 'Oturum açık';
  static const String signedOutLabel = 'Oturum kapalı';
  static const String signedOutHint =
      'Cloud eşitleme için giriş yaparak devam edebilirsin.';
  static const String openSignIn = 'Giriş ekranını aç';
}

class CountdownStrings {
  const CountdownStrings._();

  static const String dischargedTitle = 'TERHİS';
  static const String daysSinceDischargeSuffix = ' gün';
  static const String untilDelivery = 'Teslime kalan';
  static const String currentCounter = 'Güncel sayaç';
  static const String elapsed = 'Geçen';
  static const String remaining = 'Kalan';
  static const String total = 'Toplam';
  static const String safak = 'ŞAFAK';
}

class AuthStrings {
  const AuthStrings._();

  static const String pageTitle = 'Hesabınla devam et';
  static const String pageSubtitle =
      'Bulut yedekleme ve çoklu cihaz senkronizasyonu için giriş yap.';
  static const String signInTab = 'Giriş Yap';
  static const String signUpTab = 'Kayıt Ol';
  static const String emailLabel = 'E-posta';
  static const String passwordLabel = 'Şifre';
  static const String passwordRepeatLabel = 'Şifre (Tekrar)';
  static const String forgotHint = 'Şifren en az 6 karakter olmalı.';
  static const String signInButton = 'E-posta ile giriş yap';
  static const String signUpButton = 'Yeni hesap oluştur';
  static const String googleButton = 'Google ile devam et';
  static const String loadingSignIn = 'Giriş yapılıyor...';
  static const String loadingSignUp = 'Hesap oluşturuluyor...';
  static const String loadingGoogle = 'Google hesabı bağlanıyor...';
  static const String success = 'Giriş başarılı.';
  static const String invalidEmail = 'Geçerli bir e-posta gir.';
  static const String invalidPassword = 'Şifre en az 6 karakter olmalı.';
  static const String passwordMismatch = 'Şifreler eşleşmiyor.';
  static const String requiresRecentLogin =
      'Güvenlik nedeniyle hesabı silmeden önce yeniden giriş yapmalısın.';
}
