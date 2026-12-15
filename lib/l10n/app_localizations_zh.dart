// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get required => '必填';

  @override
  String get cancel => '取消';

  @override
  String get ok => '確定';

  @override
  String get invalidExportFile => '不是有效的匯出檔';

  @override
  String get templateName => '範本名稱';

  @override
  String get delete => '刪除';

  @override
  String get close => '關閉';

  @override
  String get rename => '重新命名';

  @override
  String get changeMasterPassword => '變更主密碼';

  @override
  String get templateNotFound => '範本不存在';

  @override
  String get confirmDeleteRecord => '確定刪除這筆紀錄？';

  @override
  String get addField => '新增欄位';

  @override
  String get discardChanges => '放棄變更';

  @override
  String get fillForm => '填寫表單';

  @override
  String get exportTemplateOnly => '匯出範本（不含紀錄）';

  @override
  String get deleteRecord => '刪除紀錄';

  @override
  String get passwordsMismatch => '兩次輸入的密碼不一致';

  @override
  String get save => '儲存';

  @override
  String get previewHint => '點選一列以預覽\n雙擊開啟編輯';

  @override
  String get showPii => '顯示個資';

  @override
  String showingCount(int shown, int total) {
    return '顯示 $shown / $total 筆';
  }

  @override
  String get showIdInFormHint => '預設隱藏；ID 仍會自動產生並顯示於表格中';

  @override
  String get encryptedExportHint => '需設定密碼，建議使用';

  @override
  String get searchHint => '關鍵字搜尋（所有欄位）  Ctrl+F';

  @override
  String get autoLock => '閒置自動上鎖';

  @override
  String get typeLongText => '長文字 Text';

  @override
  String get pickImportFile => '選擇匯出檔（.kfm 加密 或 .json 未加密）';

  @override
  String get maskPii => '遮罩個資';

  @override
  String get dateTo => '迄';

  @override
  String get enterFilePassword => '輸入匯出檔密碼';

  @override
  String get unlockTitle => '輸入主密碼解鎖';

  @override
  String get autoDetectPiiHint => '身分證字號、手機、電話、Email、生日等（文字欄位）';

  @override
  String get followSystem => '跟隨系統';

  @override
  String get dateFrom => '起';

  @override
  String get changeFieldType => '變更欄位類型';

  @override
  String get change => '變更';

  @override
  String get enterFieldName => '請輸入欄位名稱';

  @override
  String get enterPassword => '請輸入密碼';

  @override
  String get addAtLeastOneOption => '請至少新增一個選項';

  @override
  String get saveBeforeExport => '請先儲存範本再匯出';

  @override
  String get setExportPassword => '設定匯出密碼';

  @override
  String get setMasterPassword => '設定主密碼';

  @override
  String get settings => '設定';

  @override
  String get unlock => '解鎖';

  @override
  String get overwrite => '覆蓋';

  @override
  String get duplicateTemplate => '複製範本（不含紀錄）';

  @override
  String get manageForms => '表單管理';

  @override
  String get viewForms => '表單查看';

  @override
  String get formLayout => '表單排版';

  @override
  String get layoutJoinPrev => '與上一欄同一列';

  @override
  String get typeId => '自動編號 ID';

  @override
  String get layoutAuto => '自動（短欄位兩兩並排）';

  @override
  String get idLocked => '自動產生 ID，無法刪除';

  @override
  String get autoDetectPii => '自動偵測個資並以 * 遮罩';

  @override
  String get editTemplate => '編輯表單範本';

  @override
  String get editRecord => '編輯紀錄';

  @override
  String get editTemplateFields => '編輯範本欄位';

  @override
  String get editField => '編輯欄位';

  @override
  String get edit => '編輯';

  @override
  String get recordPreview => '紀錄預覽';

  @override
  String get templateExists => '範本已存在';

  @override
  String get templateSaved => '範本已儲存';

  @override
  String get templateUnsaved => '範本尚未儲存，確定離開？';

  @override
  String confirmDeleteField(String label) {
    return '確定刪除欄位「$label」？已存在紀錄中的此欄資料將在儲存後無法顯示。';
  }

  @override
  String confirmDeleteTemplate(String name, int count) {
    return '確定刪除「$name」及其 $count 筆紀錄？此動作無法復原。';
  }

  @override
  String get currentPasswordWrong => '目前密碼錯誤';

  @override
  String get currentPassword => '目前密碼';

  @override
  String errorOccurred(String error) {
    return '發生錯誤：$error';
  }

  @override
  String get skip => '略過';

  @override
  String get layoutFull => '獨立整列';

  @override
  String get clearFilters => '清除所有條件';

  @override
  String get light => '淺色';

  @override
  String get dark => '深色';

  @override
  String get nothingToExport => '沒有可匯出的範本';

  @override
  String get rocDateHint => '民國 年/月/日，例 113/5/12';

  @override
  String get changeTypeWarning => '此範本已有紀錄，變更類型可能使既有資料無法正確顯示，確定變更？';

  @override
  String get plainImportWarning =>
      '此檔案未加密，內容（含個資）可能已被他人讀取或修改。\n請確認檔案來源可信，確定匯入？';

  @override
  String get duplicateFieldName => '欄位名稱重複';

  @override
  String get fieldName => '欄位名稱';

  @override
  String get filter => '條件';

  @override
  String get invalidFormat => '格式錯誤';

  @override
  String get plainFile => '未加密檔案';

  @override
  String get plainExportOption => '未加密匯出（.json）';

  @override
  String get plainExport => '未加密匯出';

  @override
  String lastUpdated(String date, String time) {
    return '最後更新 $date $time';
  }

  @override
  String get typeTime => '時間 Time';

  @override
  String get rocDateSetting => '日期以民國年顯示與輸入';

  @override
  String get typeDate => '日期 Date';

  @override
  String get newPasswordTooShort => '新密碼至少 6 個字元';

  @override
  String get newPasswordMismatch => '新密碼不一致';

  @override
  String get newPassword => '新密碼';

  @override
  String get addOption => '新增選項';

  @override
  String get newTemplateTitle => '新增表單範本';

  @override
  String get newTemplate => '新增範本';

  @override
  String get addFilter => '新增條件';

  @override
  String get typeText => '文字 Text';

  @override
  String get masterPasswordWarning => '所有本地資料都會以此密碼加密。\n忘記主密碼將無法復原資料！';

  @override
  String get create => '建立';

  @override
  String exportedCount(int count) {
    return '已匯出 $count 個範本';
  }

  @override
  String importedCount(int count) {
    return '已匯入 $count 個範本';
  }

  @override
  String get noTemplates => '尚無表單範本\n請到「表單管理」新增，或從右上角選單匯入範本檔';

  @override
  String get noRecords => '尚無紀錄';

  @override
  String get unsavedLeave => '尚未儲存，確定離開？';

  @override
  String get wrongPasswordOrCorrupt => '密碼錯誤或檔案損毀';

  @override
  String get passwordTooShort => '密碼至少 6 個字元';

  @override
  String get password => '密碼';

  @override
  String get typeSet => '多選 Set';

  @override
  String get appearance => '外觀（深色 / 淺色模式）';

  @override
  String get fillFormShortcut => '填寫表單 (Ctrl+N)';

  @override
  String get showIdInForm => '在填寫表單中顯示 ID 欄位';

  @override
  String get typeList => '單選 List';

  @override
  String get mergeRecords => '合併紀錄';

  @override
  String get saveAsNew => '另存新範本';

  @override
  String get exportTemplateWithRecords => '匯出範本與紀錄';

  @override
  String get plainExportWarning => '匯出的 JSON 檔不受密碼保護，檔案內含未遮罩的個資。\n請妥善保管，確定匯出？';

  @override
  String get exportThisTemplate => '匯出此範本';

  @override
  String get exportFormat => '匯出格式';

  @override
  String get exportPlainFile => '匯出未加密檔';

  @override
  String get exportAll => '匯出所有範本';

  @override
  String exportFailed(String error) {
    return '匯出失敗：$error';
  }

  @override
  String get exportEncryptedFile => '匯出加密檔';

  @override
  String importFailed(String error) {
    return '匯入失敗：$error';
  }

  @override
  String get import => '匯入（加密 / 未加密）';

  @override
  String get contains => '包含…';

  @override
  String get encryptedExportOption => '加密匯出（.kfm）';

  @override
  String get allowOther => '加入「其他」選項（可填寫說明）';

  @override
  String get deleteTemplate => '刪除範本';

  @override
  String get deleteField => '刪除欄位';

  @override
  String get switchToLight => '切換為淺色模式';

  @override
  String get switchToDark => '切換為深色模式';

  @override
  String get repeatNewPassword => '再次輸入新密碼';

  @override
  String get repeatPassword => '再次輸入密碼';

  @override
  String get repeatMasterPassword => '再次輸入主密碼';

  @override
  String get otherDescribe => '其他（請說明）';

  @override
  String get allTemplatesFileName => '全部範本';

  @override
  String get fieldType => '內容格類型';

  @override
  String get idAfterSave => '（儲存後自動產生）';

  @override
  String get saveShortcut => '儲存 (Ctrl+S)';

  @override
  String get piiFieldOption => '個資欄位（以 * 遮罩顯示）';

  @override
  String get piiField => '個資欄位';

  @override
  String get pii => '個資';

  @override
  String get rocDateSettingHint => '例：113/05/12（資料內部仍以西元儲存）';

  @override
  String get plainExportHint => '任何人皆可讀取檔案中的個資';

  @override
  String get wrongMasterPassword => '主密碼錯誤';

  @override
  String get masterPasswordTooShort => '主密碼至少 6 個字元';

  @override
  String get masterPasswordChanged => '主密碼已變更';

  @override
  String get masterPassword => '主密碼';

  @override
  String get lock => '上鎖';

  @override
  String get appTitle => 'Kitty 表單管理';

  @override
  String get min5 => '5 分鐘';

  @override
  String get min30 => '30 分鐘';

  @override
  String get min10 => '10 分鐘';

  @override
  String recordsCount(int count) {
    return '$count 筆紀錄';
  }

  @override
  String templateFileName(String name) {
    return '${name}_範本';
  }

  @override
  String importedName(String name) {
    return '$name（匯入）';
  }

  @override
  String copyName(String name) {
    return '$name（副本）';
  }

  @override
  String fieldsCount(int count) {
    return '$count 欄位';
  }

  @override
  String fieldsAndRecords(int fields, int records) {
    return '$fields 個欄位 · $records 筆紀錄';
  }

  @override
  String templateExistsPrompt(String name) {
    return '「$name」已存在，要如何處理？';
  }

  @override
  String get other => '其他';

  @override
  String get language => '語言';

  @override
  String get about => '關於';

  @override
  String get appDescription => '本地加密表單管理工具：自訂表單範本、類 Excel 檢視、個資遮罩與加密匯入匯出。';

  @override
  String version(String version) {
    return '版本 $version';
  }

  @override
  String get templateExported => '已匯出範本（不含紀錄）';

  @override
  String get off => '關閉';

  @override
  String get checkUpdates => '檢查更新';

  @override
  String get autoCheckUpdates => '啟動時自動檢查更新';

  @override
  String get autoCheckUpdatesHint => '連線至 GitHub 查詢最新版本（不傳送任何資料）';

  @override
  String updateAvailable(String version) {
    return '有新版本 v$version';
  }

  @override
  String currentVersion(String version) {
    return '目前版本 v$version';
  }

  @override
  String upToDate(String version) {
    return '已是最新版本（v$version）';
  }

  @override
  String updateCheckFailed(String error) {
    return '無法檢查更新：$error';
  }

  @override
  String get download => '下載';

  @override
  String get later => '稍後';
}
