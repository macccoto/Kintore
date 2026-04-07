# ============================================================
#  WORKOUT.SHEET — PowerShell 自動ビルドスクリプト
#  build.ps1
#
#  使い方:
#    .\build.ps1                     # デフォルト: Electronで起動
#    .\build.ps1 -Action run         # Electronで起動
#    .\build.ps1 -Action open-html   # ブラウザでHTMLを開く
#    .\build.ps1 -Action install     # npm install のみ
#    .\build.ps1 -Action build-win   # Windows .exe ビルド
#    .\build.ps1 -Action build-mac   # macOS .dmg ビルド
#    .\build.ps1 -Action build-linux # Linux AppImage ビルド
#    .\build.ps1 -Action build-all   # 全プラットフォーム
# ============================================================

param(
  [ValidateSet("run","open-html","install","build-win","build-mac","build-linux","build-all")]
  [string]$Action = "run"
)

$ErrorActionPreference = "Stop"
$ProjectDir = $PSScriptRoot

# ─── カラー出力 ───────────────────────────
function Write-Step([string]$msg) { Write-Host "`n▶ $msg" -ForegroundColor Cyan }
function Write-OK([string]$msg)   { Write-Host "  ✓ $msg" -ForegroundColor Green }
function Write-Fail([string]$msg) { Write-Host "  ✗ $msg" -ForegroundColor Red }
function Write-Info([string]$msg) { Write-Host "  · $msg" -ForegroundColor DarkGray }

# ─── バナー ───────────────────────────────
Clear-Host
Write-Host @"

  ██╗    ██╗ ██████╗ ██████╗ ██╗  ██╗ ██████╗ ██╗   ██╗████████╗
  ██║    ██║██╔═══██╗██╔══██╗██║ ██╔╝██╔═══██╗██║   ██║╚══██╔══╝
  ██║ █╗ ██║██║   ██║██████╔╝█████╔╝ ██║   ██║██║   ██║   ██║
  ██║███╗██║██║   ██║██╔══██╗██╔═██╗ ██║   ██║██║   ██║   ██║
  ╚███╔███╔╝╚██████╔╝██║  ██║██║  ██╗╚██████╔╝╚██████╔╝   ██║
   ╚══╝╚══╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝  ╚═════╝    ╚═╝

  WORKOUT.SHEET — PowerShell Build Script  🏋️
"@ -ForegroundColor Magenta

Write-Info "Action  : $Action"
Write-Info "Project : $ProjectDir"

# ─── Node.js チェック ──────────────────────
Write-Step "Node.js / npm を確認中..."
try {
  $nv = node --version 2>&1
  $np = npm  --version 2>&1
  Write-OK "Node.js $nv  /  npm $np"
} catch {
  Write-Fail "Node.js が見つかりません。https://nodejs.org をインストールしてください。"
  exit 1
}

# ─── 依存パッケージ確認 ────────────────────
function Ensure-Modules {
  Write-Step "node_modules を確認中..."
  if (-not (Test-Path (Join-Path $ProjectDir "node_modules"))) {
    Write-Info "node_modules がありません。npm install を実行します..."
    Set-Location $ProjectDir
    npm install
    if ($LASTEXITCODE -ne 0) { Write-Fail "npm install 失敗"; exit 1 }
    Write-OK "インストール完了"
  } else {
    Write-OK "node_modules は存在します"
  }
}

# ─── 出力ファイルをリスト表示 ──────────────
function Show-Dist {
  $distPath = Join-Path $ProjectDir "dist"
  if (Test-Path $distPath) {
    Write-Info "生成ファイル:"
    Get-ChildItem $distPath -Recurse -File | ForEach-Object {
      $mb = [math]::Round($_.Length / 1MB, 1)
      Write-Info "  $($_.Name)  (${mb} MB)"
    }
  }
}

# ─── アクション別 ─────────────────────────
switch ($Action) {

  "install" {
    Write-Step "依存パッケージをインストール中..."
    Set-Location $ProjectDir
    npm install
    if ($LASTEXITCODE -eq 0) { Write-OK "完了！" } else { Write-Fail "失敗"; exit 1 }
  }

  "open-html" {
    Write-Step "ブラウザで index.html を開きます..."
    $p = Join-Path $ProjectDir "index.html"
    if (Test-Path $p) {
      Start-Process $p
      Write-OK "ブラウザで開きました！  →  $p"
    } else {
      Write-Fail "index.html が見つかりません: $p"; exit 1
    }
  }

  "run" {
    Ensure-Modules
    Write-Step "Electron アプリを起動中..."
    Write-Info "グローバルショートカット: Ctrl+Shift+G  で表示 / 非表示"
    Write-Info "終了: Ctrl+C"
    Set-Location $ProjectDir
    npx electron .
  }

  "build-win" {
    Ensure-Modules
    Write-Step "Windows 用ビルド開始..."
    Set-Location $ProjectDir
    npm run build:win
    if ($LASTEXITCODE -eq 0) { Write-OK "ビルド完了！"; Show-Dist }
    else { Write-Fail "ビルド失敗 (exit: $LASTEXITCODE)"; exit 1 }
  }

  "build-mac" {
    Ensure-Modules
    Write-Step "macOS 用ビルド開始..."
    Set-Location $ProjectDir
    npm run build:mac
    if ($LASTEXITCODE -eq 0) { Write-OK "ビルド完了！"; Show-Dist }
    else { Write-Fail "ビルド失敗"; exit 1 }
  }

  "build-linux" {
    Ensure-Modules
    Write-Step "Linux 用ビルド開始..."
    Set-Location $ProjectDir
    npm run build:linux
    if ($LASTEXITCODE -eq 0) { Write-OK "ビルド完了！"; Show-Dist }
    else { Write-Fail "ビルド失敗"; exit 1 }
  }

  "build-all" {
    Ensure-Modules
    Write-Step "全プラットフォーム ビルド開始..."
    Set-Location $ProjectDir
    npm run build:all
    if ($LASTEXITCODE -eq 0) { Write-OK "全ビルド完了！"; Show-Dist }
    else { Write-Fail "ビルド失敗"; exit 1 }
  }
}

Write-Host "`n  💪 完了！Let's workout!`n" -ForegroundColor Green
