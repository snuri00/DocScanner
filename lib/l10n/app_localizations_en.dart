// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DocScanner';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get scan => 'Scan';

  @override
  String get documents => 'Documents';

  @override
  String get folders => 'Folders';

  @override
  String get noDocuments => 'No documents yet';

  @override
  String get noFolders => 'No folders yet';

  @override
  String get noSignatures => 'No saved signatures';

  @override
  String get search => 'Search';

  @override
  String get delete => 'Delete';

  @override
  String get rename => 'Rename';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get confirm => 'Confirm';

  @override
  String get deleteConfirmTitle => 'Delete';

  @override
  String get deleteConfirmMessage =>
      'Are you sure you want to delete this item?';

  @override
  String get newFolder => 'New Folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get documentName => 'Document name';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get filter => 'Filter';

  @override
  String get original => 'Original';

  @override
  String get blackAndWhite => 'B&W';

  @override
  String get grayscale => 'Grayscale';

  @override
  String get enhanced => 'Enhanced';

  @override
  String get pages => 'Pages';

  @override
  String get addPage => 'Add Page';

  @override
  String get reorder => 'Reorder';

  @override
  String get signature => 'Signature';

  @override
  String get addSignature => 'Add Signature';

  @override
  String get savedSignatures => 'Saved Signatures';

  @override
  String get drawSignature => 'Draw';

  @override
  String get clearSignature => 'Clear';

  @override
  String get saveSignature => 'Save Signature';

  @override
  String get pdf => 'PDF';

  @override
  String get share => 'Share';

  @override
  String get sharePdf => 'Share PDF';

  @override
  String get preview => 'Preview';

  @override
  String get language => 'Language';

  @override
  String get turkish => 'Turkish';

  @override
  String get english => 'English';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String pageCount(int count) {
    return '$count pages';
  }

  @override
  String documentCount(int count) {
    return '$count documents';
  }

  @override
  String get documentCreated => 'Document created';

  @override
  String get documentDeleted => 'Document deleted';

  @override
  String get folderCreated => 'Folder created';

  @override
  String get folderDeleted => 'Folder deleted';

  @override
  String get signatureSaved => 'Signature saved';

  @override
  String get signatureDeleted => 'Signature deleted';

  @override
  String get permissionRequired => 'Permission Required';

  @override
  String get cameraPermissionMessage =>
      'Camera permission is required to scan documents';

  @override
  String get storagePermissionMessage =>
      'Storage permission is required to save documents';

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String get retake => 'Retake';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get moveToFolder => 'Move to Folder';

  @override
  String get allDocuments => 'All Documents';

  @override
  String get editDocument => 'Edit Document';

  @override
  String get noPages => 'No pages';

  @override
  String get scanDocument => 'Scan Document';

  @override
  String get importFromGallery => 'Import from Gallery';

  @override
  String get placeSignature => 'Place Signature';

  @override
  String get pinchToResize => 'Drag to move, pinch to resize';

  @override
  String get strokeWidth => 'Stroke Width';
}
