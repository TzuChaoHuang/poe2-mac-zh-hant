# PoE 2 Mac 一鍵繁中

> **使用風險與後果自負。** 這是會修改本機 `Content.ggpk` 的獨立社群工具。GGG 得依使用條款限制帳號存取、停權或終止帳號。若發生帳號處置、檔案損毀或資料遺失，使用者須自行承擔後果。在適用法律允許的範圍內，作者與貢獻者對上述後果的責任予以排除。 [免責聲明](免責聲明.md) · [GGG 官方使用條款](https://www.pathofexile.com/legal/terms-of-use-and-privacy-policy)

## 試用版：保留英文物品過濾表

這是 fork 上的試用版，用來測試漢化後物品過濾器無法載入的問題。套用時**不會**把英文的 `baseitemtypes`（物品基礎類型）、`itemclasses`（物品種類）和 `mods`（詞綴）資料表換成繁中。其餘可配對的繁中資料表、配對圖片，以及共用 `.csd` 裡的繁中詞綴說明仍會套用。因此物品基礎名稱、物品種類和詞綴名稱可能顯示英文，其他介面仍是繁中。

請先還原目前的繁中，再套用此試用版。若已套用上一份試用版，也請先還原，因為上一份仍可能把英文 `mods` 表換成繁中：

1. 關閉遊戲和官方啟動器，雙擊**目前這份已套用工具**資料夾裡的 **還原並啟動.command**，還原套用前的 `Content.ggpk`。
2. 看到啟動器的 **Launch** 後關閉啟動器，不用進遊戲。
3. 下載並解壓縮此 fork 的新試用 ZIP，雙擊試用資料夾裡的 **繁中遊玩.command**。

若目前的 `Content.ggpk`，或先前保存的繁中副本，仍把上述三張英文表其中任何一張重導成繁中，且工具找得到還原備份，試用版會先還原再重套。找不到可用備份時會停止，請先還原或用官方啟動器修復遊戲檔。已套用上一份試用版的人，基礎表可能已是英文，但 `mods` 仍是繁中，因此不會沿用那份舊的繁中 GGPK。此試用尚未在遊戲內驗證過濾器能否載入。

下載：[v1.0.3-filter-trial.2](https://github.com/TzuChaoHuang/poe2-mac-zh-hant/releases/tag/v1.0.3-filter-trial.2) 的 `PoE2-Mac-ZhHant.zip`。請勿用官方 v1.0.3 的 **更新工具.command** 覆蓋此試用資料夾。

## 下載與使用

適用於搭載 Apple Silicon（M 系列晶片）、執行 macOS 13.5 以上的 Mac，並使用安裝在預設位置的 PoE 2 官方 Mac 獨立版。

### 舊版升級請先還原

如果目前還在用舊版的日文覆蓋，請先用舊版工具還原，再升級。

1. 關閉遊戲和官方啟動器，雙擊舊版資料夾裡的 **還原並啟動.command**，還原套用前的 `Content.ggpk`。
2. 等官方啟動器檢查並完成遊戲更新。看到 **Launch** 後，直接關閉啟動器，不用進遊戲。
3. 依目前版本更新工具。
   - **v1.0.2** 玩家請雙擊 **更新工具.command**。
   - **v1.0.1 或更早版本** 的玩家請到此 fork 的 [GitHub Releases](https://github.com/TzuChaoHuang/poe2-mac-zh-hant/releases) 下載試用 ZIP 並完整解壓縮。
   - 如果已經下載並解壓縮新版 ZIP，請直接到第 4 步。
4. 雙擊新版資料夾裡的 **繁中遊玩.command**，將繁中套用到英文語系並啟動遊戲。

### 首次安裝

1. 用官方啟動器完成遊戲更新，再關閉遊戲和啟動器。
2. 到此 fork 的 [GitHub Releases](https://github.com/TzuChaoHuang/poe2-mac-zh-hant/releases) 下載試用版 `PoE2-Mac-ZhHant.zip`，解壓縮後保留整個資料夾。
3. 雙擊 **繁中遊玩.command**。若啟動器顯示 **Launch**，按下即可進入遊戲。

此試用版會把可配對的官方繁中資料表和詞綴說明套用到英文語系，但保留英文的物品基礎類型表、物品種類表與詞綴表。圖片沿用舊版已配對的圖片組，且須有完整的英文配對。物品基礎名稱、物品種類和詞綴名稱可能顯示英文。

### 還原與遊戲更新

要切回套用前的語系或更新遊戲，請先關閉遊戲和官方啟動器，再雙擊 **還原並啟動.command**。工具會還原套用前的 `Content.ggpk` 和語系，並開啟官方啟動器檢查更新。若要繼續用繁中，等更新完成後關閉啟動器，再雙擊 **繁中遊玩.command**。詳見[使用說明](使用說明.txt)。

**第一次開啟：** 從瀏覽器下載的檔案，第一次雙擊會被 macOS 擋下，請到「系統設定 → 隱私權與安全性」按「強制打開」。只需對第一個打開的檔案做一次；工具啟動時會解除同一包內附程式（另一個啟動檔、更新工具、`runtime/node`、`lib/ggpk-fileops`）的下載隔離標記，其餘不必再各自核准。

如果已套用繁中，更新工具前請先按上方步驟還原並關閉啟動器。此試用資料夾裡的 **更新工具.command** 只會下載此 fork 的試用 ZIP。只有更新工具會連網，「繁中遊玩」與「還原並啟動」不連網。

**免強制打開的安裝方式：** 在「終端機」貼上下面這行指令。

```sh
cd ~/Downloads && curl -fLO https://github.com/TzuChaoHuang/poe2-mac-zh-hant/releases/download/v1.0.3-filter-trial.2/PoE2-Mac-ZhHant.zip && unzip -oq PoE2-Mac-ZhHant.zip && open PoE2-一鍵繁中
```

## 原始碼與授權

Release ZIP 已附 Apple Silicon 版 Node.js 和原生 GGPK 檔案操作工具，可直接執行。此儲存庫提供腳本、GGPK 工具的 C 原始碼、`ooz-wasm` 及對應原始碼。Node.js、`ooz-wasm` 的版本、來源與授權檔位置見 [內附軟體與原始碼](source/來源.md)。
