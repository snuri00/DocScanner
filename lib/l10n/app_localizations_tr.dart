// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'DocScanner';

  @override
  String get home => 'Ana Sayfa';

  @override
  String get settings => 'Ayarlar';

  @override
  String get scan => 'Tara';

  @override
  String get documents => 'Belgeler';

  @override
  String get folders => 'Klasörler';

  @override
  String get noDocuments => 'Henüz belge yok';

  @override
  String get noFolders => 'Henüz klasör yok';

  @override
  String get noSignatures => 'Kayıtlı imza yok';

  @override
  String get search => 'Ara';

  @override
  String get delete => 'Sil';

  @override
  String get rename => 'Yeniden Adlandır';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get ok => 'Tamam';

  @override
  String get confirm => 'Onayla';

  @override
  String get deleteConfirmTitle => 'Sil';

  @override
  String get deleteConfirmMessage =>
      'Bu öğeyi silmek istediğinizden emin misiniz?';

  @override
  String get newFolder => 'Yeni Klasör';

  @override
  String get folderName => 'Klasör adı';

  @override
  String get documentName => 'Belge adı';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galeri';

  @override
  String get filter => 'Filtre';

  @override
  String get original => 'Orijinal';

  @override
  String get blackAndWhite => 'S&B';

  @override
  String get grayscale => 'Gri Tonlama';

  @override
  String get enhanced => 'Geliştirilmiş';

  @override
  String get pages => 'Sayfalar';

  @override
  String get addPage => 'Sayfa Ekle';

  @override
  String get reorder => 'Sırala';

  @override
  String get signature => 'İmza';

  @override
  String get addSignature => 'İmza Ekle';

  @override
  String get savedSignatures => 'Kayıtlı İmzalar';

  @override
  String get drawSignature => 'Çiz';

  @override
  String get clearSignature => 'Temizle';

  @override
  String get saveSignature => 'İmzayı Kaydet';

  @override
  String get pdf => 'PDF';

  @override
  String get share => 'Paylaş';

  @override
  String get sharePdf => 'PDF Paylaş';

  @override
  String get preview => 'Önizleme';

  @override
  String get language => 'Dil';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'İngilizce';

  @override
  String get darkMode => 'Karanlık Mod';

  @override
  String pageCount(int count) {
    return '$count sayfa';
  }

  @override
  String documentCount(int count) {
    return '$count belge';
  }

  @override
  String get documentCreated => 'Belge oluşturuldu';

  @override
  String get documentDeleted => 'Belge silindi';

  @override
  String get folderCreated => 'Klasör oluşturuldu';

  @override
  String get folderDeleted => 'Klasör silindi';

  @override
  String get signatureSaved => 'İmza kaydedildi';

  @override
  String get signatureDeleted => 'İmza silindi';

  @override
  String get permissionRequired => 'İzin Gerekli';

  @override
  String get cameraPermissionMessage =>
      'Belge taramak için kamera izni gereklidir';

  @override
  String get storagePermissionMessage =>
      'Belgeleri kaydetmek için depolama izni gereklidir';

  @override
  String get goToSettings => 'Ayarlara Git';

  @override
  String get retake => 'Yeniden Çek';

  @override
  String get done => 'Tamam';

  @override
  String get next => 'İleri';

  @override
  String get back => 'Geri';

  @override
  String get moveToFolder => 'Klasöre Taşı';

  @override
  String get allDocuments => 'Tüm Belgeler';

  @override
  String get editDocument => 'Belgeyi Düzenle';

  @override
  String get noPages => 'Sayfa yok';

  @override
  String get scanDocument => 'Belge Tara';

  @override
  String get importFromGallery => 'Galeriden İçe Aktar';

  @override
  String get placeSignature => 'İmzayı Yerleştir';

  @override
  String get pinchToResize =>
      'Taşımak için sürükleyin, boyutlandırmak için sıkıştırın';

  @override
  String get strokeWidth => 'Kalınlık';
}
