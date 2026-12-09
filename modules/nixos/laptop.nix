{ ... }:
{
  # ノートPC向けネットワーク (Wi-Fi)
  networking.networkmanager.enable = true;

  # バッテリー残量監視 (Noctalia Shell 等での表示に必要)
  services.upower.enable = true;

  # ThinkPad の BIOS / ファームウェア更新 (LVFS)
  services.fwupd.enable = true;

  # 省電力・ThinkPad バッテリー充電上限設定 (TLP)
  # ※ Noctalia Shell 等の UI から電源プロファイルを切り替えたい場合は
  #    tlp.enable = false にして power-profiles-daemon.enable = true に変更する
  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";

      # バッテリー劣化防止のため 80% で充電停止
      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80;
    };
  };

  # 蓋を閉じた時の動作
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  services.fprintd.enable = true;
  nixpkgs.overlays = [
      (final: prev: {
        libfprint = prev.libfprint.overrideAttrs (old: {
          version = "1.94.10-git";
          src = prev.fetchFromGitLab {
            domain = "gitlab.freedesktop.org";
            owner = "libfprint";
            repo = "libfprint";
            rev = "e7d5dff00aec813df43ed8d13dcd5b5e6ee1ca9b";
            sha256 = "0gc407mrhk2sf2dcnsnhnvz6l9i9x4k58cwzk76kybh0v1f1d15l";
          };
          # 仮想デバイスエミュレータのテストによるタイムアウト防止
          doCheck = false;
        });
      })
    ];
  security.pam.services = {
    sudo.fprintAuth = true;
    swaylock.fprintAuth = true;
    sddm.fprintAuth = true;
  };

  # 指紋リーダー搭載モデルの場合は以下を有効化
  # services.fprintd.enable = true;
}
