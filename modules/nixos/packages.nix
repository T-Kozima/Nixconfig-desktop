{ inputs, pkgs, ... }:
{
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    # 開発ツール・コンパイラ
    automake
    cmake
    docker-compose
    gcc
    gdb
    gh
    gnumake
    neovim
    nodejs
    rustup
    vscode.fhs

    # CLI ユーティリティ
    bat
    btop
    curl
    direnv
    eza
    fd
    fzf
    gnupg
    htop
    jq
    mpd
    ripgrep
    tmux
    tree
    unzip
    wget
    wireshark
    zoxide

    # ターミナル・ブラウザ
    kitty
    tilix
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
