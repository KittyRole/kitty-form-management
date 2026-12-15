# Kitty 表單管理 (Kitty Form Management)

本地、加密的表單管理工具（Flutter：Linux / Windows / Android / macOS）。

- 自訂表單範本：Text、長文字、Date、Time、List（單選）、Set（多選），List/Set 可加「其他」
- 類 Excel 表格檢視、條件檢索；桌面版以紙本表單樣式填寫
- 個資以 `*` 遮罩（欄位標記 + 自動偵測）
- 本地資料以主密碼加密（PBKDF2 + AES-256-GCM）
- 加密 / 未加密匯入匯出；可單獨匯出範本（不含紀錄）
- 民國日期、繁體中文 / English、深色 / 淺色模式

## 開發

```sh
flutter pub get
flutter test
flutter run -d linux   # or windows / macos / android
```

表單範本檔（例如 `seed/`）只保留在本機，不納入版本控制；以 App 的「匯入」載入。

## 發佈

推送 `v*` 標籤即由 GitHub Actions 建置並發佈 Linux `.deb` / `.tar.gz`、Windows 單一 `.exe` / 安裝檔、各 CPU 架構的 `.apk`：

```sh
git tag v0.1.0 && git push origin v0.1.0
```

Android 正式簽章：在 repo secrets 設定 `ANDROID_KEYSTORE_BASE64`、`ANDROID_KEYSTORE_PASSWORD`、`ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD`（未設定時使用 debug 簽章）。
