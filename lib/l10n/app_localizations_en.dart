// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get required => 'Required';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get invalidExportFile => 'Not a valid export file';

  @override
  String get templateName => 'Template name';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get rename => 'Rename';

  @override
  String get changeMasterPassword => 'Change master password';

  @override
  String get templateNotFound => 'Template not found';

  @override
  String get confirmDeleteRecord => 'Delete this record?';

  @override
  String get addField => 'Add field';

  @override
  String get discardChanges => 'Discard changes';

  @override
  String get fillForm => 'Fill in form';

  @override
  String get exportTemplateOnly => 'Export template (no records)';

  @override
  String get deleteRecord => 'Delete record';

  @override
  String get passwordsMismatch => 'Passwords do not match';

  @override
  String get save => 'Save';

  @override
  String get previewHint => 'Click a row to preview\nDouble-click to edit';

  @override
  String get showPii => 'Show personal data';

  @override
  String showingCount(int shown, int total) {
    return 'Showing $shown / $total';
  }

  @override
  String get showIdInFormHint =>
      'Hidden by default; IDs are still generated and shown in the table';

  @override
  String get encryptedExportHint => 'Password protected (recommended)';

  @override
  String get searchHint => 'Search all fields  Ctrl+F';

  @override
  String get autoLock => 'Auto-lock when idle';

  @override
  String get typeLongText => 'Long text';

  @override
  String get pickImportFile =>
      'Choose an export file (.kfm encrypted or .json)';

  @override
  String get maskPii => 'Mask personal data';

  @override
  String get dateTo => 'To';

  @override
  String get enterFilePassword => 'Enter file password';

  @override
  String get unlockTitle => 'Enter master password';

  @override
  String get autoDetectPiiHint =>
      'ID numbers, phones, emails, birthdays… (text fields)';

  @override
  String get followSystem => 'System';

  @override
  String get dateFrom => 'From';

  @override
  String get changeFieldType => 'Change field type';

  @override
  String get change => 'Change';

  @override
  String get enterFieldName => 'Enter a field name';

  @override
  String get enterPassword => 'Enter a password';

  @override
  String get addAtLeastOneOption => 'Add at least one option';

  @override
  String get saveBeforeExport => 'Save the template before exporting';

  @override
  String get setExportPassword => 'Set export password';

  @override
  String get setMasterPassword => 'Set master password';

  @override
  String get settings => 'Settings';

  @override
  String get unlock => 'Unlock';

  @override
  String get overwrite => 'Overwrite';

  @override
  String get duplicateTemplate => 'Duplicate (no records)';

  @override
  String get manageForms => 'Manage forms';

  @override
  String get viewForms => 'View forms';

  @override
  String get formLayout => 'Form layout';

  @override
  String get layoutJoinPrev => 'Same row as previous';

  @override
  String get typeId => 'Auto ID';

  @override
  String get layoutAuto => 'Auto (pair short fields)';

  @override
  String get idLocked => 'Auto-generated ID, cannot be deleted';

  @override
  String get autoDetectPii => 'Detect personal data and mask with *';

  @override
  String get editTemplate => 'Edit template';

  @override
  String get editRecord => 'Edit record';

  @override
  String get editTemplateFields => 'Edit template fields';

  @override
  String get editField => 'Edit field';

  @override
  String get edit => 'Edit';

  @override
  String get recordPreview => 'Record preview';

  @override
  String get templateExists => 'Template already exists';

  @override
  String get templateSaved => 'Template saved';

  @override
  String get templateUnsaved => 'Template not saved. Leave anyway?';

  @override
  String confirmDeleteField(String label) {
    return 'Delete field \"$label\"? Existing data in this field will no longer be shown.';
  }

  @override
  String confirmDeleteTemplate(String name, int count) {
    return 'Delete \"$name\" and its $count records? This cannot be undone.';
  }

  @override
  String get currentPasswordWrong => 'Current password is wrong';

  @override
  String get currentPassword => 'Current password';

  @override
  String errorOccurred(String error) {
    return 'Error: $error';
  }

  @override
  String get skip => 'Skip';

  @override
  String get layoutFull => 'Full row';

  @override
  String get clearFilters => 'Clear all filters';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get nothingToExport => 'No templates to export';

  @override
  String get rocDateHint => 'ROC y/m/d, e.g. 113/5/12';

  @override
  String get changeTypeWarning =>
      'This template has records. Changing the type may break how existing data is shown. Continue?';

  @override
  String get plainImportWarning =>
      'This file is not encrypted; its contents (including personal data) may have been read or changed.\nOnly import files from a trusted source. Continue?';

  @override
  String get duplicateFieldName => 'Field name already used';

  @override
  String get fieldName => 'Field name';

  @override
  String get filter => 'Filter';

  @override
  String get invalidFormat => 'Invalid format';

  @override
  String get plainFile => 'Unencrypted file';

  @override
  String get plainExportOption => 'Unencrypted (.json)';

  @override
  String get plainExport => 'Unencrypted export';

  @override
  String lastUpdated(String date, String time) {
    return 'Updated $date $time';
  }

  @override
  String get typeTime => 'Time';

  @override
  String get rocDateSetting => 'Show and enter dates in ROC (Minguo) years';

  @override
  String get typeDate => 'Date';

  @override
  String get newPasswordTooShort =>
      'New password must be at least 6 characters';

  @override
  String get newPasswordMismatch => 'New passwords do not match';

  @override
  String get newPassword => 'New password';

  @override
  String get addOption => 'Add option';

  @override
  String get newTemplateTitle => 'New form template';

  @override
  String get newTemplate => 'New template';

  @override
  String get addFilter => 'Add filter';

  @override
  String get typeText => 'Text';

  @override
  String get masterPasswordWarning =>
      'All local data is encrypted with this password.\nIf you forget it, the data cannot be recovered!';

  @override
  String get create => 'Create';

  @override
  String exportedCount(int count) {
    return 'Exported $count template(s)';
  }

  @override
  String importedCount(int count) {
    return 'Imported $count template(s)';
  }

  @override
  String get noTemplates =>
      'No form templates yet\nCreate one in \"Manage forms\" or import a file from the top-right menu';

  @override
  String get noRecords => 'No records yet';

  @override
  String get unsavedLeave => 'Not saved. Leave anyway?';

  @override
  String get wrongPasswordOrCorrupt => 'Wrong password or damaged file';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get password => 'Password';

  @override
  String get typeSet => 'Multiple choice (Set)';

  @override
  String get appearance => 'Appearance (dark / light)';

  @override
  String get fillFormShortcut => 'Fill in form (Ctrl+N)';

  @override
  String get showIdInForm => 'Show ID field in the form';

  @override
  String get typeList => 'Single choice (List)';

  @override
  String get mergeRecords => 'Merge records';

  @override
  String get saveAsNew => 'Save as new';

  @override
  String get exportTemplateWithRecords => 'Export template with records';

  @override
  String get plainExportWarning =>
      'The JSON file is not password protected and contains unmasked personal data.\nKeep it safe. Continue?';

  @override
  String get exportThisTemplate => 'Export this template';

  @override
  String get exportFormat => 'Export format';

  @override
  String get exportPlainFile => 'Export unencrypted file';

  @override
  String get exportAll => 'Export all templates';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get exportEncryptedFile => 'Export encrypted file';

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get import => 'Import (encrypted / plain)';

  @override
  String get contains => 'Contains…';

  @override
  String get encryptedExportOption => 'Encrypted (.kfm)';

  @override
  String get allowOther => 'Add an \"Other\" option (with text)';

  @override
  String get deleteTemplate => 'Delete template';

  @override
  String get deleteField => 'Delete field';

  @override
  String get switchToLight => 'Switch to light mode';

  @override
  String get switchToDark => 'Switch to dark mode';

  @override
  String get repeatNewPassword => 'Repeat new password';

  @override
  String get repeatPassword => 'Repeat password';

  @override
  String get repeatMasterPassword => 'Repeat master password';

  @override
  String get otherDescribe => 'Other (please specify)';

  @override
  String get allTemplatesFileName => 'all_templates';

  @override
  String get fieldType => 'Field type';

  @override
  String get idAfterSave => '(generated on save)';

  @override
  String get saveShortcut => 'Save (Ctrl+S)';

  @override
  String get piiFieldOption => 'Personal data (shown masked with *)';

  @override
  String get piiField => 'Personal data field';

  @override
  String get pii => 'Personal data';

  @override
  String get rocDateSettingHint =>
      'e.g. 113/05/12 (stored internally as Gregorian dates)';

  @override
  String get plainExportHint => 'Anyone can read the personal data in the file';

  @override
  String get wrongMasterPassword => 'Wrong master password';

  @override
  String get masterPasswordTooShort =>
      'Master password must be at least 6 characters';

  @override
  String get masterPasswordChanged => 'Master password changed';

  @override
  String get masterPassword => 'Master password';

  @override
  String get lock => 'Lock';

  @override
  String get appTitle => 'Kitty Form Management';

  @override
  String get min5 => '5 minutes';

  @override
  String get min30 => '30 minutes';

  @override
  String get min10 => '10 minutes';

  @override
  String recordsCount(int count) {
    return '$count records';
  }

  @override
  String templateFileName(String name) {
    return '${name}_template';
  }

  @override
  String importedName(String name) {
    return '$name (imported)';
  }

  @override
  String copyName(String name) {
    return '$name (copy)';
  }

  @override
  String fieldsCount(int count) {
    return '$count fields';
  }

  @override
  String fieldsAndRecords(int fields, int records) {
    return '$fields fields · $records records';
  }

  @override
  String templateExistsPrompt(String name) {
    return '\"$name\" already exists. What would you like to do?';
  }

  @override
  String get other => 'Other';

  @override
  String get language => 'Language';

  @override
  String get about => 'About';

  @override
  String get appDescription =>
      'Local, encrypted form manager: custom templates, spreadsheet view, personal-data masking and encrypted import/export.';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get templateExported => 'Template exported (no records)';

  @override
  String get off => 'Off';

  @override
  String get checkUpdates => 'Check for updates';

  @override
  String get autoCheckUpdates => 'Check for updates at startup';

  @override
  String get autoCheckUpdatesHint =>
      'Asks GitHub for the latest version (no data is sent)';

  @override
  String updateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String currentVersion(String version) {
    return 'Current version $version';
  }

  @override
  String upToDate(String version) {
    return 'You\'re up to date ($version)';
  }

  @override
  String updateCheckFailed(String error) {
    return 'Couldn\'t check for updates: $error';
  }

  @override
  String get download => 'Download';

  @override
  String get later => 'Later';
}
