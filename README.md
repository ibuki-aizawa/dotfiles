# dotfiles

どの OS でも、**`~/repo/dotfiles` に clone → `setup-links` を実行** でシンボリックリンクが張られます。
（`.profile.ps1` が `~/repo/dotfiles/help.ps1` を読み込むため、clone 先は `~/repo/dotfiles` にしてください）

| OS / シェル | リンク作成 | パッケージ |
| --- | --- | --- |
| Windows (PowerShell 5.1 / 7) | `.\setup-links.ps1` | `.\winget-install.ps1` |
| Linux (bash / zsh) | `bash setup-links.sh` | `bash apt-install.sh` |
| macOS (zsh) | `bash setup-links.sh` | `bash setup-macos.sh` |

`setup-links` は何度実行しても大丈夫です。既存のリンクは張り直し、リンクではない既存ファイルは `<name>.bak.<日時>` に退避します。

## 張られるリンク

| リポジトリ | Linux / macOS | Windows |
| --- | --- | --- |
| `.profile.ps1` | - | `~\.profile.ps1`（PowerShell 5.1 / 7 の `$PROFILE` から読み込み） |
| `.bashrc` | `~/.bashrc` | - |
| `.zshrc` | `~/.zshrc` | - |
| `.inputrc` | `~/.inputrc` | - |
| `.vimrc` | `~/.vimrc` | `~\.vimrc` |
| `nvim/` | `~/.config/nvim` | `~\AppData\Local\nvim` |
| `.emacs.d/` | `~/.emacs.d` | - |
| `.ripgreprc` | `~/.ripgreprc` | - |
| `.npmrc` | `~/.npmrc` | `~\.npmrc` |

---

## Windows (PowerShell 5.1 / PowerShell 7)

### 1. 準備（初回のみ）

- **開発者モードを有効にする**: 設定 → システム → 開発者向け → 開発者モード をオン
  （これで管理者権限なしでシンボリックリンクを作れます。オンにしない場合は管理者として実行してください）
- **実行ポリシーを変える**: PowerShell 5.1 は既定でスクリプトを実行できないため、5.1 で一度だけ実行します

```ps1
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

### 2. clone してリンクを張る

```ps1
winget install Git.Git   # git がなければ
git clone https://github.com/ibuki-aizawa/dotfiles.git ~\repo\dotfiles
cd ~\repo\dotfiles

.\setup-links.ps1
```

`setup-links.ps1` は PowerShell 5.1 / 7 のどちらから実行してもよく、次の 2 つの `$PROFILE` に `~\.profile.ps1` を読み込む行を追加します（追加済みならスキップ）。

- `Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`（5.1）
- `Documents\PowerShell\Microsoft.PowerShell_profile.ps1`（7）

### 3. ツールのインストール

```ps1
.\winget-install.ps1

# vim-plug (nvim)
iwr -useb https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim |`
    ni "$(@($env:XDG_DATA_HOME, $env:LOCALAPPDATA)[$null -eq $env:XDG_DATA_HOME])/nvim-data/site/autoload/plug.vim" -Force

nvim +PlugInstall
```

### `libfzf.dll` が見つからないとき

`winget-install.ps1` で gcc / make / cmake が入っているので、ビルドします。

```ps1
# Path に追加: C:\Program Files (x86)\GnuWin32\bin
cd ~\AppData\Local\nvim-data\plugged\telescope-fzf-native.nvim
make
```

---

## Linux (bash / zsh)

```bash
mkdir -p ~/repo
git clone https://github.com/ibuki-aizawa/dotfiles.git ~/repo/dotfiles
cd ~/repo/dotfiles

bash setup-links.sh
bash apt-install.sh
```

Linux だけで必要な設定:

```bash
# zsh をログインシェルにする
sudo usermod -s /bin/zsh $(id -un)

# 既定のエディタ
sudo update-alternatives --config editor

# peda (gdb)
git clone https://github.com/longld/peda.git ~/repo/peda
echo "source ~/repo/peda/peda.py" >> ~/.gdbinit
```

続けて、共通の手順（[シェル・エディタの追加ツール](#シェルエディタの追加ツール-linux--macos)）を実行します。

---

## macOS (zsh)

```bash
mkdir -p ~/repo
git clone https://github.com/ibuki-aizawa/dotfiles.git ~/repo/dotfiles
cd ~/repo/dotfiles

bash setup-links.sh
bash setup-macos.sh   # Homebrew とツール一式
```

続けて、共通の手順（[シェル・エディタの追加ツール](#シェルエディタの追加ツール-linux--macos)）を実行します。

---

## シェル・エディタの追加ツール (Linux / macOS)

`.zshrc` / `.bashrc` が `~/repo` 以下を読み込みます。

```bash
# Powerlevel10k
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/repo/powerlevel10k

# z
git clone https://github.com/rupa/z.git ~/repo/z

# nvm / node（macOS は setup-macos.sh で導入済み）
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
nvm install --lts
nvm use --lts

# rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# npm のグローバルパッケージ
bash setup-npm.sh

# vim-plug (nvim)
sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs \
       https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
nvim +PlugInstall
```

## links

- https://github.com/romkatv/powerlevel10k
- https://github.com/junegunn/vim-plug
- https://github.com/neoclide/coc.nvim
- https://github.com/github/copilot.vim
