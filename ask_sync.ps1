# 由主 repo 的 post-commit hook 呼叫：問使用者要不要同步到 GitHub Pages
# 用 WScript.Shell 的 Popup 而非 MessageBox，因為它可以設逾時——
# 從腳本或 GUI 工具 commit 時不會有人看著螢幕，不能無限期卡住。

$ErrorActionPreference = 'Stop'
$shell = New-Object -ComObject WScript.Shell

# Popup(訊息, 逾時秒數, 標題, 4=Yes/No + 32=問號圖示)
# 回傳 6=Yes, 7=No, -1=逾時
$answer = $shell.Popup(
  "weight_editor.html 剛剛 commit 了。`n`n要現在同步到 GitHub Pages，讓同事拿到新版嗎？`n`n（60 秒沒回應就當作否，之後可以自己點桌面的「同步牌庫工具」）",
  60, '同步牌庫工具', 4 + 32)

if ($answer -ne 6) { exit 0 }

# 不要加 2>&1：PowerShell 5.1 會把原生指令（git）的 stderr 包成 ErrorRecord，
# 配上 sync.ps1 裡的 ErrorActionPreference='Stop' 會被 git 的無害警告噎到。
# sync.ps1 用 Write-Output，正常輸出從成功串流就抓得到。
$out = & (Join-Path $PSScriptRoot 'sync.ps1') | Out-String

if ($LASTEXITCODE -eq 0 -and $out -notmatch '\[失敗\]') {
  $shell.Popup($out, 20, '同步完成', 64) | Out-Null   # 64 = 資訊圖示
} else {
  $shell.Popup("同步沒有成功：`n`n$out", 0, '同步失敗', 16) | Out-Null   # 16 = 錯誤圖示，不逾時
}
