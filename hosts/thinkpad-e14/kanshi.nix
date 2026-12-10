{ ... }:

{
  # Home Managerを通じて、chronotokeiユーザー向けにkanshiを設定
  home-manager.users.chronotokei = {
    services.kanshi = {
      enable = true;
      # Niriセッションの起動に同期してkanshiを自動起動する設定
      systemdTarget = "graphical-session.target";

      settings = [
        # 内蔵ディスプレイ単体時のプロファイル
        {
          profile = {
            name = "single-monitor";
            outputs = [
              {
                criteria = "eDP-1";
                status = "enable";
                scale = 1.0;
                position = "0,0";
              }
            ];
          };
        }
        # 外部モニター接続時のデュアルモニタープロファイル（常に内蔵ディスプレイの右側に配置）
        # eDP-1: 1920x1200 / scale 1.0（論理幅 1920）のため、2枚目は x=1920, y=0 に配置
        {
          profile = {
            name = "dual-monitor";
            outputs = [
              {
                criteria = "eDP-1";
                status = "enable";
                scale = 1.0;
                position = "0,0";
              }
              {
                criteria = "*";
                status = "enable";
                position = "1920,0";
              }
            ];
          };
        }
      ];
    };
  };
}
