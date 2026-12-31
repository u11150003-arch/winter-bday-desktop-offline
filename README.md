# WINTER Bday Desktop (離線整合版)

將原本分散於多個外部網站的內容整合為單一離線可用專案，並針對舊版 iMac Safari 進行相容性修正：

- **主桌面**：`index.html`（已本地化 `98.css`、字型與所有圖示，所有連結皆指向站內相對路徑，點擊後維持原本開新視窗／內嵌視窗設定）
- **WINTER WILDWEST**：`apps/wildwest/index.html`（左／中／右三支影片已替換為本地 `.mp4` 檔案）
- **WINTER PLAYLIST**：`apps/playlist/index.html`（移除 `importmap` / ES Module、改用舊版 Safari 相容的本地 `three.min.js`、修補 `createConicGradient` 與可選鏈 `?.` 語法，並打包全部 16 首 `.mp3` 與封面圖）
- **生咖網站**：`apps/cafe/index.html`（打包 `music.mp3` 並移除外部字型阻擋）
- **WINTER Photobooth 拍貼**：`apps/photobooth/index.html`（所有素材轉為 `.png` 以相容舊版 Safari < 14）

## 在無網路的舊版 iMac 上使用方式

1. 在 GitHub 頁面按 **Code → Download ZIP** 下載並解壓縮到 iMac。
2. **推薦方式（拍貼相機與 3D 貼圖最穩定）**：雙擊 `start_offline_mac.command`（若 macOS 提示權限，請右鍵 → 打開，或在終端機執行 `chmod +x start_offline_mac.command`）。它會自動啟動本機伺服器並以 Safari 開啟。
3. **直接開啟方式**：也可直接雙擊 `index.html` 以 Safari 開啟瀏覽。
