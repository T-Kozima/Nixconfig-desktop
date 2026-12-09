{ pkgs, ... }:

# デスクトップ (home/home.nix) と WSL (home/wsl.nix) の両方から import する共通パッケージ。
# Neovim 本体は home/common/neovim.nix で導入している。
{
  home.packages = with pkgs; [
    # 開発ツール・コンパイラ
    automake
    cmake
    docker-compose
    gcc
    gdb
    gnumake
    nodejs
    (python3.withPackages (ps: with ps; [
      numpy
      scipy
      matplotlib
      sympy
    ]))
    rustup
    typst
    uv

    # Git / Nix ツール
    comma
    gh
    ghq
    git
    lazygit
    nh
    nix-output-monitor
    nix-tree

    # CLI ユーティリティ
    bat
    btop
    curl
    direnv
    eza
    fastfetch
    fd
    fzf
    gnupg
    htop
    jq
    ncdu
    p7zip
    poppler-utils
    ripgrep
    tmux
    tree
    unzip
    wget
    zip
    zoxide
  ];
}
