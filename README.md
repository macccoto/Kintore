# WORKOUT.SHEET 🏋️

筋トレメニュー＆YouTube動画リンク付きチートシート。
胸・背中・肩・腕・腹・脚の全24種目収録。

## 機能一覧
- 💪 部位別フィルター（胸・背中・肩・腕・腹・脚）
- 🎯 難易度フィルター（初級・中級・上級）
- 🔍 リアルタイム検索（ハイライト付き）
- ▶  YouTubeリンク（各種目の解説動画へ直接）
- 🖼  YouTubeサムネイルプレビュー
- ★  お気に入り登録（ローカルストレージ保存）
- ✅ 進捗チェック（完了種目をマーク）
- 📊 進捗バー表示
- 📅 今日のワークアウト提案（曜日ベース）
- 🌙 ダークモード / ライトモード切替

## 今日のワークアウト（週間プラン）
| 曜日 | 部位 |
|------|------|
| 月   | 胸・肩 |
| 火   | 背中・腕 |
| 水   | 腹・脚 |
| 木   | 胸・肩 |
| 金   | 背中・脚 |
| 土   | 腹・腕 |
| 日   | 胸・腕 |

## セットアップ

### HTML版（Node.js 不要）
```
index.html をダブルクリック or ブラウザで開く
```

### PowerShellで起動
```powershell
# ブラウザで開く
.\build.ps1 -Action open-html

# Electronアプリとして起動
.\build.ps1 -Action run

# Windows用インストーラーをビルド
.\build.ps1 -Action build-win
```

### npm で直接
```powershell
npm install
npm start
```

## グローバルショートカット
- `Ctrl+Shift+G` — どこからでもアプリを表示 / 非表示

## ファイル構成
```
workout-cheatsheet/
├── index.html    # メインUI（全機能込み）
├── main.js       # Electronメインプロセス
├── package.json  # 設定・ビルド設定
├── build.ps1     # PowerShell自動化スクリプト
└── assets/
    ├── icon.ico      # Windows インストーラー用（任意）
    ├── icon.icns     # macOS 用（任意）
    ├── icon.png      # ウィンドウアイコン・Linux用（推奨 256×256px）
    └── tray-icon.png # トレイアイコン（任意・未配置でも動作）
```

ローカル開発では `assets` 内の画像がなくても Electron は起動します。配布用 `.exe` ビルドでは `icon.ico` などの用意を推奨します。
