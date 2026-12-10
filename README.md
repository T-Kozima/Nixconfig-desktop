# NixOS Dotfiles 構成ガイド

このリポジトリは **「入口 (`flake.nix`)」「マシンごと (`hosts/`)」「OS 機能の部品 (`modules/nixos/`)」「ユーザー環境 (`home/`)」** の 4 層で構成されています。

## ディレクトリ構造

```text
dotfiles/
├── flake.nix                          # 全体の入口（外部 Flake の追加・ホスト一覧）
├── flake.lock                         # バージョン固定ファイル（手動編集しない）
├── wallpapers/                        # 壁紙画像置き場
│
├── hosts/                             # マシン（ホスト）ごとの設定
│   ├── common/
│   │   └── default.nix                # デスクトップ＆ThinkPad 共通の基盤設定
│   ├── nixos/                         # 現在のデスクトップ PC 固有
│   │   ├── default.nix                # ホスト名・MT7922 Bluetooth カーネルパッチ
│   │   ├── hardware-configuration.nix # ハードウェア / ディスク自動生成ファイル
│   │   ├── kanshi.nix                 # モニター配置（DP-3 / HDMI-A-1）
│   │   └── btusb-mt7922-3614.patch    # デスクトップ用 Bluetooth パッチ
│   ├── thinkpad-e14/                  # ThinkPad E14 Gen 8 固有
│   │   ├── default.nix                # ホスト名・AMD Ryzen AI 設定・Win 時刻ズレ対策
│   │   ├── hardware-configuration.nix # 実機導入時に nixos-generate-config で上書き
│   │   └── kanshi.nix                 # モニター配置（eDP-1 左 / 外部モニター常時右側）
│   └── wsl/                           # WSL 固有
│       └── default.nix                # GUI 不要の WSL 用ホスト設定
│
├── modules/nixos/                     # 再利用する OS 機能ごとの部品
│   ├── nix.nix                        # Flake 設定・自動 GC・allowUnfree・nix-ld 等
│   ├── i18n.nix                       # タイムゾーン・日本語・fcitx5 (Mozc)
│   ├── docker.nix                     # Docker 有効化
│   ├── bluetooth.nix                  # Bluetooth・blueman 設定
│   ├── desktop.nix                    # Niri・SDDM・Noctalia・フォント・Portal・swaylock PAM
│   ├── laptop.nix                     # ノート PC 向け（NetworkManager・TLP 80% 上限・upower・fwupd・蓋動作）
│   └── wsl.nix                        # WSL 固有のサービス・fish 設定
│
└── home/                              # ユーザー環境（Home Manager）
    ├── home.nix                       # デスクトップ / ThinkPad 用ユーザー設定（環境変数・GTK/Qt テーマ・XDG）
    ├── packages.nix                   # デスクトップ専用の GUI アプリ・Wayland ツール
    ├── programs.nix                   # fish / starship / alacritty / foot / fuzzel の詳細設定
    ├── noctalia.nix                   # Noctalia Shell の Home Manager 設定
    ├── noctalia/settings.json         # Noctalia Shell 設定本体（デスクトップ / ThinkPad 共通）
    ├── niri.kdl                       # Niri のキーバインド・ウィンドウ・出力設定
    ├── quickshell/                    # Quickshell の QML 設定
    ├── slideshow.fish                 # 壁紙スライドショースクリプト（手動実行用）
    ├── wsl.nix                        # WSL 用のユーザー環境設定
    └── common/                        # デスクトップ＆WSL 共通のユーザー設定
        ├── packages.nix               # デスクトップ＆WSL 共通の CLI・開発ツール
        ├── neovim.nix                 # Neovim のシンボリックリンク設定
        └── nvim/init.lua              # Neovim 設定本体（保存即反映）
```

## 「〜したいとき」どのファイルを編集する？

| やりたいこと | 編集するファイル |
| :--- | :--- |
| デスクトップ用の GUI アプリ・Wayland ツールを入れたい | `home/packages.nix` |
| CLI・開発ツール（デスクトップ＆WSL 共通）を入れたい | `home/common/packages.nix` |
| fish / starship / alacritty / foot / fuzzel の設定を変えたい | `home/programs.nix` |
| GTK / Qt テーマ・環境変数（`EDITOR` 等）を変えたい | `home/home.nix` |
| Niri のキーバインド・倍率・タッチパッド・TrackPoint を調整したい | `home/niri.kdl` |
| Neovim の設定を変えたい | `home/common/nvim/init.lua`（リビルド不要で即反映） |
| SDDM・フォント・Noctalia・Portal などデスクトップ基盤を変えたい | `modules/nixos/desktop.nix` |
| ThinkPad の充電上限・省電力・指紋認証・蓋を閉じた動作を変えたい | `modules/nixos/laptop.nix` |
| ThinkPad だけのハードウェア設定やデュアルブート設定を変えたい | `hosts/thinkpad-e14/default.nix` |
| デスクトップ PC のモニター配置を変えたい | `hosts/nixos/kanshi.nix` |
| ThinkPad のモニター配置を変えたい | `hosts/thinkpad-e14/kanshi.nix` |
| 日本語入力（fcitx5）やロケールを変えたい | `modules/nixos/i18n.nix` |
| 許可する非自由 / 古いパッケージを追加したい | `modules/nixos/nix.nix` |
| 新しい外部 Flake や新しい PC を追加したい | `flake.nix` |

## 反映コマンド

```bash
# 現在のデスクトップ PC
sudo nixos-rebuild switch --flake ~/dotfiles#nixos

# ThinkPad E14 Gen 8
sudo nixos-rebuild switch --flake ~/dotfiles#thinkpad-e14

# WSL (x86_64 / aarch64)
sudo nixos-rebuild switch --flake .#wsl-x86_64
sudo nixos-rebuild switch --flake .#wsl-aarch64
```

## 新規マシン（ThinkPad E14 Gen 8）導入メモ

1. Windows 側で **BitLocker 無効化**・**高速スタートアップ無効化**・パーティション縮小（BIOS の Secure Boot もオフ）。
2. NixOS `unstable` の最新 ISO で起動し、Linux パーティションを `/mnt`、既存の Windows EFI パーティションを `/mnt/boot`（フォーマットしない）にマウント。
3. このリポジトリをクローンし、`nixos-generate-config --root /mnt` で生成された `hardware-configuration.nix` を `hosts/thinkpad-e14/hardware-configuration.nix` に上書き。
4. `sudo nixos-install --flake .#thinkpad-e14` を実行し、再起動後に `chronotokei` のパスワードを設定する。
