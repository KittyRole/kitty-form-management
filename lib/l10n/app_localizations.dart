import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @required.
  ///
  /// In zh, this message translates to:
  /// **'必填'**
  String get required;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In zh, this message translates to:
  /// **'確定'**
  String get ok;

  /// No description provided for @invalidExportFile.
  ///
  /// In zh, this message translates to:
  /// **'不是有效的匯出檔'**
  String get invalidExportFile;

  /// No description provided for @templateName.
  ///
  /// In zh, this message translates to:
  /// **'範本名稱'**
  String get templateName;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'刪除'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'關閉'**
  String get close;

  /// No description provided for @rename.
  ///
  /// In zh, this message translates to:
  /// **'重新命名'**
  String get rename;

  /// No description provided for @changeMasterPassword.
  ///
  /// In zh, this message translates to:
  /// **'變更主密碼'**
  String get changeMasterPassword;

  /// No description provided for @templateNotFound.
  ///
  /// In zh, this message translates to:
  /// **'範本不存在'**
  String get templateNotFound;

  /// No description provided for @confirmDeleteRecord.
  ///
  /// In zh, this message translates to:
  /// **'確定刪除這筆紀錄？'**
  String get confirmDeleteRecord;

  /// No description provided for @addField.
  ///
  /// In zh, this message translates to:
  /// **'新增欄位'**
  String get addField;

  /// No description provided for @discardChanges.
  ///
  /// In zh, this message translates to:
  /// **'放棄變更'**
  String get discardChanges;

  /// No description provided for @fillForm.
  ///
  /// In zh, this message translates to:
  /// **'填寫表單'**
  String get fillForm;

  /// No description provided for @exportTemplateOnly.
  ///
  /// In zh, this message translates to:
  /// **'匯出範本（不含紀錄）'**
  String get exportTemplateOnly;

  /// No description provided for @deleteRecord.
  ///
  /// In zh, this message translates to:
  /// **'刪除紀錄'**
  String get deleteRecord;

  /// No description provided for @passwordsMismatch.
  ///
  /// In zh, this message translates to:
  /// **'兩次輸入的密碼不一致'**
  String get passwordsMismatch;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'儲存'**
  String get save;

  /// No description provided for @previewHint.
  ///
  /// In zh, this message translates to:
  /// **'點選一列以預覽\n雙擊開啟編輯'**
  String get previewHint;

  /// No description provided for @showPii.
  ///
  /// In zh, this message translates to:
  /// **'顯示個資'**
  String get showPii;

  /// No description provided for @showingCount.
  ///
  /// In zh, this message translates to:
  /// **'顯示 {shown} / {total} 筆'**
  String showingCount(int shown, int total);

  /// No description provided for @showIdInFormHint.
  ///
  /// In zh, this message translates to:
  /// **'預設隱藏；ID 仍會自動產生並顯示於表格中'**
  String get showIdInFormHint;

  /// No description provided for @encryptedExportHint.
  ///
  /// In zh, this message translates to:
  /// **'需設定密碼，建議使用'**
  String get encryptedExportHint;

  /// No description provided for @searchHint.
  ///
  /// In zh, this message translates to:
  /// **'關鍵字搜尋（所有欄位）  Ctrl+F'**
  String get searchHint;

  /// No description provided for @autoLock.
  ///
  /// In zh, this message translates to:
  /// **'閒置自動上鎖'**
  String get autoLock;

  /// No description provided for @typeLongText.
  ///
  /// In zh, this message translates to:
  /// **'長文字 Text'**
  String get typeLongText;

  /// No description provided for @pickImportFile.
  ///
  /// In zh, this message translates to:
  /// **'選擇匯出檔（.kfm 加密 或 .json 未加密）'**
  String get pickImportFile;

  /// No description provided for @maskPii.
  ///
  /// In zh, this message translates to:
  /// **'遮罩個資'**
  String get maskPii;

  /// No description provided for @dateTo.
  ///
  /// In zh, this message translates to:
  /// **'迄'**
  String get dateTo;

  /// No description provided for @enterFilePassword.
  ///
  /// In zh, this message translates to:
  /// **'輸入匯出檔密碼'**
  String get enterFilePassword;

  /// No description provided for @unlockTitle.
  ///
  /// In zh, this message translates to:
  /// **'輸入主密碼解鎖'**
  String get unlockTitle;

  /// No description provided for @autoDetectPiiHint.
  ///
  /// In zh, this message translates to:
  /// **'身分證字號、手機、電話、Email、生日等（文字欄位）'**
  String get autoDetectPiiHint;

  /// No description provided for @followSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟隨系統'**
  String get followSystem;

  /// No description provided for @dateFrom.
  ///
  /// In zh, this message translates to:
  /// **'起'**
  String get dateFrom;

  /// No description provided for @changeFieldType.
  ///
  /// In zh, this message translates to:
  /// **'變更欄位類型'**
  String get changeFieldType;

  /// No description provided for @change.
  ///
  /// In zh, this message translates to:
  /// **'變更'**
  String get change;

  /// No description provided for @enterFieldName.
  ///
  /// In zh, this message translates to:
  /// **'請輸入欄位名稱'**
  String get enterFieldName;

  /// No description provided for @enterPassword.
  ///
  /// In zh, this message translates to:
  /// **'請輸入密碼'**
  String get enterPassword;

  /// No description provided for @addAtLeastOneOption.
  ///
  /// In zh, this message translates to:
  /// **'請至少新增一個選項'**
  String get addAtLeastOneOption;

  /// No description provided for @saveBeforeExport.
  ///
  /// In zh, this message translates to:
  /// **'請先儲存範本再匯出'**
  String get saveBeforeExport;

  /// No description provided for @setExportPassword.
  ///
  /// In zh, this message translates to:
  /// **'設定匯出密碼'**
  String get setExportPassword;

  /// No description provided for @setMasterPassword.
  ///
  /// In zh, this message translates to:
  /// **'設定主密碼'**
  String get setMasterPassword;

  /// No description provided for @settings.
  ///
  /// In zh, this message translates to:
  /// **'設定'**
  String get settings;

  /// No description provided for @unlock.
  ///
  /// In zh, this message translates to:
  /// **'解鎖'**
  String get unlock;

  /// No description provided for @overwrite.
  ///
  /// In zh, this message translates to:
  /// **'覆蓋'**
  String get overwrite;

  /// No description provided for @duplicateTemplate.
  ///
  /// In zh, this message translates to:
  /// **'複製範本（不含紀錄）'**
  String get duplicateTemplate;

  /// No description provided for @manageForms.
  ///
  /// In zh, this message translates to:
  /// **'表單管理'**
  String get manageForms;

  /// No description provided for @viewForms.
  ///
  /// In zh, this message translates to:
  /// **'表單查看'**
  String get viewForms;

  /// No description provided for @formLayout.
  ///
  /// In zh, this message translates to:
  /// **'表單排版'**
  String get formLayout;

  /// No description provided for @layoutJoinPrev.
  ///
  /// In zh, this message translates to:
  /// **'與上一欄同一列'**
  String get layoutJoinPrev;

  /// No description provided for @typeId.
  ///
  /// In zh, this message translates to:
  /// **'自動編號 ID'**
  String get typeId;

  /// No description provided for @layoutAuto.
  ///
  /// In zh, this message translates to:
  /// **'自動（短欄位兩兩並排）'**
  String get layoutAuto;

  /// No description provided for @idLocked.
  ///
  /// In zh, this message translates to:
  /// **'自動產生 ID，無法刪除'**
  String get idLocked;

  /// No description provided for @autoDetectPii.
  ///
  /// In zh, this message translates to:
  /// **'自動偵測個資並以 * 遮罩'**
  String get autoDetectPii;

  /// No description provided for @editTemplate.
  ///
  /// In zh, this message translates to:
  /// **'編輯表單範本'**
  String get editTemplate;

  /// No description provided for @editRecord.
  ///
  /// In zh, this message translates to:
  /// **'編輯紀錄'**
  String get editRecord;

  /// No description provided for @editTemplateFields.
  ///
  /// In zh, this message translates to:
  /// **'編輯範本欄位'**
  String get editTemplateFields;

  /// No description provided for @editField.
  ///
  /// In zh, this message translates to:
  /// **'編輯欄位'**
  String get editField;

  /// No description provided for @edit.
  ///
  /// In zh, this message translates to:
  /// **'編輯'**
  String get edit;

  /// No description provided for @recordPreview.
  ///
  /// In zh, this message translates to:
  /// **'紀錄預覽'**
  String get recordPreview;

  /// No description provided for @templateExists.
  ///
  /// In zh, this message translates to:
  /// **'範本已存在'**
  String get templateExists;

  /// No description provided for @templateSaved.
  ///
  /// In zh, this message translates to:
  /// **'範本已儲存'**
  String get templateSaved;

  /// No description provided for @templateUnsaved.
  ///
  /// In zh, this message translates to:
  /// **'範本尚未儲存，確定離開？'**
  String get templateUnsaved;

  /// No description provided for @confirmDeleteField.
  ///
  /// In zh, this message translates to:
  /// **'確定刪除欄位「{label}」？已存在紀錄中的此欄資料將在儲存後無法顯示。'**
  String confirmDeleteField(String label);

  /// No description provided for @confirmDeleteTemplate.
  ///
  /// In zh, this message translates to:
  /// **'確定刪除「{name}」及其 {count} 筆紀錄？此動作無法復原。'**
  String confirmDeleteTemplate(String name, int count);

  /// No description provided for @currentPasswordWrong.
  ///
  /// In zh, this message translates to:
  /// **'目前密碼錯誤'**
  String get currentPasswordWrong;

  /// No description provided for @currentPassword.
  ///
  /// In zh, this message translates to:
  /// **'目前密碼'**
  String get currentPassword;

  /// No description provided for @errorOccurred.
  ///
  /// In zh, this message translates to:
  /// **'發生錯誤：{error}'**
  String errorOccurred(String error);

  /// No description provided for @skip.
  ///
  /// In zh, this message translates to:
  /// **'略過'**
  String get skip;

  /// No description provided for @layoutFull.
  ///
  /// In zh, this message translates to:
  /// **'獨立整列'**
  String get layoutFull;

  /// No description provided for @clearFilters.
  ///
  /// In zh, this message translates to:
  /// **'清除所有條件'**
  String get clearFilters;

  /// No description provided for @light.
  ///
  /// In zh, this message translates to:
  /// **'淺色'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get dark;

  /// No description provided for @nothingToExport.
  ///
  /// In zh, this message translates to:
  /// **'沒有可匯出的範本'**
  String get nothingToExport;

  /// No description provided for @rocDateHint.
  ///
  /// In zh, this message translates to:
  /// **'民國 年/月/日，例 113/5/12'**
  String get rocDateHint;

  /// No description provided for @changeTypeWarning.
  ///
  /// In zh, this message translates to:
  /// **'此範本已有紀錄，變更類型可能使既有資料無法正確顯示，確定變更？'**
  String get changeTypeWarning;

  /// No description provided for @plainImportWarning.
  ///
  /// In zh, this message translates to:
  /// **'此檔案未加密，內容（含個資）可能已被他人讀取或修改。\n請確認檔案來源可信，確定匯入？'**
  String get plainImportWarning;

  /// No description provided for @duplicateFieldName.
  ///
  /// In zh, this message translates to:
  /// **'欄位名稱重複'**
  String get duplicateFieldName;

  /// No description provided for @fieldName.
  ///
  /// In zh, this message translates to:
  /// **'欄位名稱'**
  String get fieldName;

  /// No description provided for @filter.
  ///
  /// In zh, this message translates to:
  /// **'條件'**
  String get filter;

  /// No description provided for @invalidFormat.
  ///
  /// In zh, this message translates to:
  /// **'格式錯誤'**
  String get invalidFormat;

  /// No description provided for @plainFile.
  ///
  /// In zh, this message translates to:
  /// **'未加密檔案'**
  String get plainFile;

  /// No description provided for @plainExportOption.
  ///
  /// In zh, this message translates to:
  /// **'未加密匯出（.json）'**
  String get plainExportOption;

  /// No description provided for @plainExport.
  ///
  /// In zh, this message translates to:
  /// **'未加密匯出'**
  String get plainExport;

  /// No description provided for @lastUpdated.
  ///
  /// In zh, this message translates to:
  /// **'最後更新 {date} {time}'**
  String lastUpdated(String date, String time);

  /// No description provided for @typeTime.
  ///
  /// In zh, this message translates to:
  /// **'時間 Time'**
  String get typeTime;

  /// No description provided for @rocDateSetting.
  ///
  /// In zh, this message translates to:
  /// **'日期以民國年顯示與輸入'**
  String get rocDateSetting;

  /// No description provided for @typeDate.
  ///
  /// In zh, this message translates to:
  /// **'日期 Date'**
  String get typeDate;

  /// No description provided for @newPasswordTooShort.
  ///
  /// In zh, this message translates to:
  /// **'新密碼至少 6 個字元'**
  String get newPasswordTooShort;

  /// No description provided for @newPasswordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'新密碼不一致'**
  String get newPasswordMismatch;

  /// No description provided for @newPassword.
  ///
  /// In zh, this message translates to:
  /// **'新密碼'**
  String get newPassword;

  /// No description provided for @addOption.
  ///
  /// In zh, this message translates to:
  /// **'新增選項'**
  String get addOption;

  /// No description provided for @newTemplateTitle.
  ///
  /// In zh, this message translates to:
  /// **'新增表單範本'**
  String get newTemplateTitle;

  /// No description provided for @newTemplate.
  ///
  /// In zh, this message translates to:
  /// **'新增範本'**
  String get newTemplate;

  /// No description provided for @addFilter.
  ///
  /// In zh, this message translates to:
  /// **'新增條件'**
  String get addFilter;

  /// No description provided for @typeText.
  ///
  /// In zh, this message translates to:
  /// **'文字 Text'**
  String get typeText;

  /// No description provided for @masterPasswordWarning.
  ///
  /// In zh, this message translates to:
  /// **'所有本地資料都會以此密碼加密。\n忘記主密碼將無法復原資料！'**
  String get masterPasswordWarning;

  /// No description provided for @create.
  ///
  /// In zh, this message translates to:
  /// **'建立'**
  String get create;

  /// No description provided for @exportedCount.
  ///
  /// In zh, this message translates to:
  /// **'已匯出 {count} 個範本'**
  String exportedCount(int count);

  /// No description provided for @importedCount.
  ///
  /// In zh, this message translates to:
  /// **'已匯入 {count} 個範本'**
  String importedCount(int count);

  /// No description provided for @noTemplates.
  ///
  /// In zh, this message translates to:
  /// **'尚無表單範本\n請到「表單管理」新增，或從右上角選單匯入範本檔'**
  String get noTemplates;

  /// No description provided for @noRecords.
  ///
  /// In zh, this message translates to:
  /// **'尚無紀錄'**
  String get noRecords;

  /// No description provided for @unsavedLeave.
  ///
  /// In zh, this message translates to:
  /// **'尚未儲存，確定離開？'**
  String get unsavedLeave;

  /// No description provided for @wrongPasswordOrCorrupt.
  ///
  /// In zh, this message translates to:
  /// **'密碼錯誤或檔案損毀'**
  String get wrongPasswordOrCorrupt;

  /// No description provided for @passwordTooShort.
  ///
  /// In zh, this message translates to:
  /// **'密碼至少 6 個字元'**
  String get passwordTooShort;

  /// No description provided for @password.
  ///
  /// In zh, this message translates to:
  /// **'密碼'**
  String get password;

  /// No description provided for @typeSet.
  ///
  /// In zh, this message translates to:
  /// **'多選 Set'**
  String get typeSet;

  /// No description provided for @appearance.
  ///
  /// In zh, this message translates to:
  /// **'外觀（深色 / 淺色模式）'**
  String get appearance;

  /// No description provided for @fillFormShortcut.
  ///
  /// In zh, this message translates to:
  /// **'填寫表單 (Ctrl+N)'**
  String get fillFormShortcut;

  /// No description provided for @showIdInForm.
  ///
  /// In zh, this message translates to:
  /// **'在填寫表單中顯示 ID 欄位'**
  String get showIdInForm;

  /// No description provided for @typeList.
  ///
  /// In zh, this message translates to:
  /// **'單選 List'**
  String get typeList;

  /// No description provided for @mergeRecords.
  ///
  /// In zh, this message translates to:
  /// **'合併紀錄'**
  String get mergeRecords;

  /// No description provided for @saveAsNew.
  ///
  /// In zh, this message translates to:
  /// **'另存新範本'**
  String get saveAsNew;

  /// No description provided for @exportTemplateWithRecords.
  ///
  /// In zh, this message translates to:
  /// **'匯出範本與紀錄'**
  String get exportTemplateWithRecords;

  /// No description provided for @plainExportWarning.
  ///
  /// In zh, this message translates to:
  /// **'匯出的 JSON 檔不受密碼保護，檔案內含未遮罩的個資。\n請妥善保管，確定匯出？'**
  String get plainExportWarning;

  /// No description provided for @exportThisTemplate.
  ///
  /// In zh, this message translates to:
  /// **'匯出此範本'**
  String get exportThisTemplate;

  /// No description provided for @exportFormat.
  ///
  /// In zh, this message translates to:
  /// **'匯出格式'**
  String get exportFormat;

  /// No description provided for @exportPlainFile.
  ///
  /// In zh, this message translates to:
  /// **'匯出未加密檔'**
  String get exportPlainFile;

  /// No description provided for @exportAll.
  ///
  /// In zh, this message translates to:
  /// **'匯出所有範本'**
  String get exportAll;

  /// No description provided for @exportFailed.
  ///
  /// In zh, this message translates to:
  /// **'匯出失敗：{error}'**
  String exportFailed(String error);

  /// No description provided for @exportEncryptedFile.
  ///
  /// In zh, this message translates to:
  /// **'匯出加密檔'**
  String get exportEncryptedFile;

  /// No description provided for @importFailed.
  ///
  /// In zh, this message translates to:
  /// **'匯入失敗：{error}'**
  String importFailed(String error);

  /// No description provided for @import.
  ///
  /// In zh, this message translates to:
  /// **'匯入（加密 / 未加密）'**
  String get import;

  /// No description provided for @contains.
  ///
  /// In zh, this message translates to:
  /// **'包含…'**
  String get contains;

  /// No description provided for @encryptedExportOption.
  ///
  /// In zh, this message translates to:
  /// **'加密匯出（.kfm）'**
  String get encryptedExportOption;

  /// No description provided for @allowOther.
  ///
  /// In zh, this message translates to:
  /// **'加入「其他」選項（可填寫說明）'**
  String get allowOther;

  /// No description provided for @deleteTemplate.
  ///
  /// In zh, this message translates to:
  /// **'刪除範本'**
  String get deleteTemplate;

  /// No description provided for @deleteField.
  ///
  /// In zh, this message translates to:
  /// **'刪除欄位'**
  String get deleteField;

  /// No description provided for @switchToLight.
  ///
  /// In zh, this message translates to:
  /// **'切換為淺色模式'**
  String get switchToLight;

  /// No description provided for @switchToDark.
  ///
  /// In zh, this message translates to:
  /// **'切換為深色模式'**
  String get switchToDark;

  /// No description provided for @repeatNewPassword.
  ///
  /// In zh, this message translates to:
  /// **'再次輸入新密碼'**
  String get repeatNewPassword;

  /// No description provided for @repeatPassword.
  ///
  /// In zh, this message translates to:
  /// **'再次輸入密碼'**
  String get repeatPassword;

  /// No description provided for @repeatMasterPassword.
  ///
  /// In zh, this message translates to:
  /// **'再次輸入主密碼'**
  String get repeatMasterPassword;

  /// No description provided for @otherDescribe.
  ///
  /// In zh, this message translates to:
  /// **'其他（請說明）'**
  String get otherDescribe;

  /// No description provided for @allTemplatesFileName.
  ///
  /// In zh, this message translates to:
  /// **'全部範本'**
  String get allTemplatesFileName;

  /// No description provided for @fieldType.
  ///
  /// In zh, this message translates to:
  /// **'內容格類型'**
  String get fieldType;

  /// No description provided for @idAfterSave.
  ///
  /// In zh, this message translates to:
  /// **'（儲存後自動產生）'**
  String get idAfterSave;

  /// No description provided for @saveShortcut.
  ///
  /// In zh, this message translates to:
  /// **'儲存 (Ctrl+S)'**
  String get saveShortcut;

  /// No description provided for @piiFieldOption.
  ///
  /// In zh, this message translates to:
  /// **'個資欄位（以 * 遮罩顯示）'**
  String get piiFieldOption;

  /// No description provided for @piiField.
  ///
  /// In zh, this message translates to:
  /// **'個資欄位'**
  String get piiField;

  /// No description provided for @pii.
  ///
  /// In zh, this message translates to:
  /// **'個資'**
  String get pii;

  /// No description provided for @rocDateSettingHint.
  ///
  /// In zh, this message translates to:
  /// **'例：113/05/12（資料內部仍以西元儲存）'**
  String get rocDateSettingHint;

  /// No description provided for @plainExportHint.
  ///
  /// In zh, this message translates to:
  /// **'任何人皆可讀取檔案中的個資'**
  String get plainExportHint;

  /// No description provided for @wrongMasterPassword.
  ///
  /// In zh, this message translates to:
  /// **'主密碼錯誤'**
  String get wrongMasterPassword;

  /// No description provided for @masterPasswordTooShort.
  ///
  /// In zh, this message translates to:
  /// **'主密碼至少 6 個字元'**
  String get masterPasswordTooShort;

  /// No description provided for @masterPasswordChanged.
  ///
  /// In zh, this message translates to:
  /// **'主密碼已變更'**
  String get masterPasswordChanged;

  /// No description provided for @masterPassword.
  ///
  /// In zh, this message translates to:
  /// **'主密碼'**
  String get masterPassword;

  /// No description provided for @lock.
  ///
  /// In zh, this message translates to:
  /// **'上鎖'**
  String get lock;

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'Kitty 表單管理'**
  String get appTitle;

  /// No description provided for @min5.
  ///
  /// In zh, this message translates to:
  /// **'5 分鐘'**
  String get min5;

  /// No description provided for @min30.
  ///
  /// In zh, this message translates to:
  /// **'30 分鐘'**
  String get min30;

  /// No description provided for @min10.
  ///
  /// In zh, this message translates to:
  /// **'10 分鐘'**
  String get min10;

  /// No description provided for @recordsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 筆紀錄'**
  String recordsCount(int count);

  /// No description provided for @templateFileName.
  ///
  /// In zh, this message translates to:
  /// **'{name}_範本'**
  String templateFileName(String name);

  /// No description provided for @importedName.
  ///
  /// In zh, this message translates to:
  /// **'{name}（匯入）'**
  String importedName(String name);

  /// No description provided for @copyName.
  ///
  /// In zh, this message translates to:
  /// **'{name}（副本）'**
  String copyName(String name);

  /// No description provided for @fieldsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 欄位'**
  String fieldsCount(int count);

  /// No description provided for @fieldsAndRecords.
  ///
  /// In zh, this message translates to:
  /// **'{fields} 個欄位 · {records} 筆紀錄'**
  String fieldsAndRecords(int fields, int records);

  /// No description provided for @templateExistsPrompt.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」已存在，要如何處理？'**
  String templateExistsPrompt(String name);

  /// No description provided for @other.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get other;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'語言'**
  String get language;

  /// No description provided for @about.
  ///
  /// In zh, this message translates to:
  /// **'關於'**
  String get about;

  /// No description provided for @appDescription.
  ///
  /// In zh, this message translates to:
  /// **'本地加密表單管理工具：自訂表單範本、類 Excel 檢視、個資遮罩與加密匯入匯出。'**
  String get appDescription;

  /// No description provided for @version.
  ///
  /// In zh, this message translates to:
  /// **'版本 {version}'**
  String version(String version);

  /// No description provided for @templateExported.
  ///
  /// In zh, this message translates to:
  /// **'已匯出範本（不含紀錄）'**
  String get templateExported;

  /// No description provided for @off.
  ///
  /// In zh, this message translates to:
  /// **'關閉'**
  String get off;

  /// No description provided for @checkUpdates.
  ///
  /// In zh, this message translates to:
  /// **'檢查更新'**
  String get checkUpdates;

  /// No description provided for @autoCheckUpdates.
  ///
  /// In zh, this message translates to:
  /// **'啟動時自動檢查更新'**
  String get autoCheckUpdates;

  /// No description provided for @autoCheckUpdatesHint.
  ///
  /// In zh, this message translates to:
  /// **'連線至 GitHub 查詢最新版本（不傳送任何資料）'**
  String get autoCheckUpdatesHint;

  /// No description provided for @updateAvailable.
  ///
  /// In zh, this message translates to:
  /// **'有新版本 v{version}'**
  String updateAvailable(String version);

  /// No description provided for @currentVersion.
  ///
  /// In zh, this message translates to:
  /// **'目前版本 v{version}'**
  String currentVersion(String version);

  /// No description provided for @upToDate.
  ///
  /// In zh, this message translates to:
  /// **'已是最新版本（v{version}）'**
  String upToDate(String version);

  /// No description provided for @updateCheckFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法檢查更新：{error}'**
  String updateCheckFailed(String error);

  /// No description provided for @download.
  ///
  /// In zh, this message translates to:
  /// **'下載'**
  String get download;

  /// No description provided for @later.
  ///
  /// In zh, this message translates to:
  /// **'稍後'**
  String get later;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
