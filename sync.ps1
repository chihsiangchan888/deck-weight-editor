# 把主檔同步到這個 GitHub Pages repo 並推上去
# 由 sync.bat 呼叫（.bat 只能是純英文，cmd.exe 讀不懂 UTF-8 中文）

$ErrorActionPreference = 'Stop'
$Src  = 'E:\牌庫調整工具\weight_editor.html'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Dst  = Join-Path $Here 'index.html'
$Url  = 'https://chihsiangchan888.github.io/deck-weight-editor/'

function Fail($msg) { Write-Host "`n[失敗] $msg" -ForegroundColor Red; exit 1 }

Write-Host "`n=== 同步牌庫權重編輯器到 GitHub Pages ===`n"

if (-not (Test-Path -LiteralPath $Src)) { Fail "找不到主檔：$Src" }

Copy-Item -LiteralPath $Src -Destination $Dst -Force
$a = (Get-FileHash -LiteralPath $Src -Algorithm SHA256).Hash
$b = (Get-FileHash -LiteralPath $Dst -Algorithm SHA256).Hash
if ($a -ne $b) { Fail '複製後兩邊 SHA-256 不一致' }
Write-Host "[1/3] 已複製主檔，SHA-256 相符 ($($a.Substring(0,12))...)"

Set-Location -LiteralPath $Here

# 用 status --porcelain：git diff 抓不到未追蹤的新檔案
$changes = git status --porcelain

if (-not $changes) {
  Write-Host "[2/3] 內容沒有變動，不需要更新"
  Write-Host "`n網址：$Url"
  exit 0
}

git add -A
git commit -m "sync weight_editor.html" | Out-Null
if (-not $?) { Fail 'commit 失敗' }
Write-Host "[2/3] 已 commit"

git push
if (-not $?) { Fail 'push 失敗，請檢查網路或 GitHub 登入狀態' }
Write-Host "[3/3] 已推送到 GitHub"

Write-Host "`n完成。約一到兩分鐘後生效，同事重新整理就是新版。"
Write-Host "網址：$Url"
