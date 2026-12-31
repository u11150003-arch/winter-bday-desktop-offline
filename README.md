# WINTER Bday Desktop (離線整合版｜Mac & Windows PC 通用)
GitHub Repository：https://github.com/u11150003-arch/winter-bday-desktop-offline

GitHub Pages 網址（建置完成後約 1～2 分鐘可開啟）：https://u11150003-arch.github.io/winter-bday-desktop-offline/

將原本分散於多個外部網站的內容整合為單一可離線使用的專案，同時支援 **無網路舊版 iMac (Safari)** 與 **一般 Windows PC**：

- **主桌面**：`index.html`（`Pixelated MS Sans Serif` + `Arial` + 系統預設無襯線字體；維持原本開新視窗／內嵌視窗設定）
- **WINTER WILDWEST**：`apps/wildwest/index.html`（左／中／右三支影片已替換為本地 `.mp4`）
- **WINTER PLAYLIST**：`apps/playlist/index.html`（修正舊版 Safari 無法播放問題，打包全部 16 首 `.mp3`、封面圖與離線 `Orbitron`、`Syne`、`Chocolate Classical Sans` 字型）
- **生咖網站**：`apps/cafe/index.html`（打包 `music.mp3`）
- **WINTER Photobooth 拍貼**：`apps/photobooth/index.html`（全部素材轉 `.png` 相容舊版 Safari，套用 `Pixelated MS Sans Serif` + `Arial` + 系統預設無襯線字體，並支援線上／離線雙模式 QR Code 下載）

## 離線使用方式

先在有網路處點擊 GitHub 頁面 **Code → Download ZIP** 下載並解壓縮到電腦。

### Mac（含舊版 iMac）
- 雙擊 **`start_offline_mac.command`**（首次若出現安全性警告，請右鍵 → **打開**）。
- 會自動在本機啟動 `offline_server.py` 並用 Safari 開啟 `http://127.0.0.1:8787/`（完全不需外網）。

### Windows PC
- 雙擊 **`start_offline_windows.bat`**。
- 會自動在本機啟動 `offline_server.py` 並用預設瀏覽器開啟 `http://127.0.0.1:8787/`（若電腦未安裝 Python 則會自動改開 `index.html`）。

## 拍貼 QR Code 下載說明
- **線上（GitHub Pages）**：自動使用暫存圖床產生 QR Code，手機直接掃描即可下載。
- **無網路現場（透過啟動腳本執行）**：電腦本身就是本機伺服器，拍完照仍會產生 QR Code 並將照片存入 `saved_photos/`；只要電腦與訪客手機連上同一台無外網 Wi-Fi 分享器（或電腦熱點），手機掃描 QR Code 即可免外網下載照片。
