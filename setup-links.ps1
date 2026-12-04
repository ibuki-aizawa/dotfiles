# dotfiles のシンボリックリンクを張る (Windows PowerShell 5.1 / PowerShell 7)
#
#   .\setup-links.ps1
#
# - 開発者モードが有効なら一般ユーザーで実行できる (無効なら管理者で実行する)
# - 何度実行してもよい (既存のリンクは張り直す)
# - リンクではない既存ファイルは <name>.bak.<日時> に退避する
# - PowerShell 5.1 / 7 両方の $PROFILE に ~/.profile.ps1 を読み込む行を追加する

$ErrorActionPreference = 'Stop'

$dotfiles = $PSScriptRoot
$stamp = Get-Date -Format 'yyyyMMddHHmmss'

function Backup-Item($path) {
  $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
  if (-not $item) { return }

  if ($item.LinkType) {
    # 既存のシンボリックリンク/ジャンクションは削除して張り直す
    # (ディレクトリのリンクは Delete() でリンクだけを消す)
    $item.Delete()
  } else {
    Move-Item -LiteralPath $path -Destination "$path.bak.$stamp"
    Write-Host "backup: $path -> $path.bak.$stamp"
  }
}

function New-Link($name, $dst) {
  $src = Join-Path $dotfiles $name
  Backup-Item $dst

  $parent = Split-Path $dst -Parent
  if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }

  # PowerShell 5.1 の New-Item は開発者モードでも管理者権限を要求するため mklink を使う
  $dirFlag = if (Test-Path $src -PathType Container) { '/D ' } else { '' }
  $out = cmd /c "mklink $dirFlag`"$dst`" `"$src`"" 2>&1
  if ($LASTEXITCODE -ne 0) {
    # PowerShell 5.1 は BOM なし UTF-8 を正しく読めないため、文字列は ASCII にしておく
    throw "mklink failed: $out`nEnable Developer Mode, or run this script as Administrator."
  }
  Write-Host "link:   $dst -> $src"
}

New-Link '.profile.ps1' "$HOME\.profile.ps1"
New-Link '.vimrc'       "$HOME\.vimrc"
New-Link '.npmrc'       "$HOME\.npmrc"
New-Link 'nvim'         "$env:LOCALAPPDATA\nvim"

# $PROFILE から ~/.profile.ps1 を読み込む
# (Documents が OneDrive にリダイレクトされていても正しい場所を使う)
$documents = [Environment]::GetFolderPath('MyDocuments')
$profiles = @(
  "$documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1" # PowerShell 5.1
  "$documents\PowerShell\Microsoft.PowerShell_profile.ps1"        # PowerShell 7
)
$loader = @'
$script = "$HOME\.profile.ps1"
if (Test-Path $script) {
  . $script
} else {
  Write-Warning "$script is not found."
}
'@

foreach ($p in $profiles) {
  $text = ''
  if (Test-Path $p) {
    $text = [IO.File]::ReadAllText($p)
    if ($text -match [regex]::Escape('.profile.ps1')) {
      Write-Host "skip:   $p (already loads .profile.ps1)"
      continue
    }
    Copy-Item -LiteralPath $p -Destination "$p.bak.$stamp"
    $text = $text.TrimEnd() + "`r`n`r`n"
  } else {
    New-Item -ItemType Directory -Force -Path (Split-Path $p -Parent) | Out-Null
  }
  [IO.File]::WriteAllText($p, $text + $loader + "`r`n", (New-Object Text.UTF8Encoding $false))
  Write-Host "profile: $p"
}
