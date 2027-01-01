{ config, ... }:

let
  ssid = "NixOS IoT";
  interface = "wlp3s0";

in
{
  boot.kernelParams = [ "cfg80211.ieee80211_regdom=NL" ];

  # Wireless access point
  services.hostapd = {
    enable = true;

    radios.${interface} = {
      band = "2g";
      channel = 6;

      networks.${interface} = {
        ssid = ssid;

        authentication = {
          mode = "wpa2-sha256";
          wpaPasswordFile = config.age.secrets.wifi-ap-password.path;
        };
      };
    };
  };

  # Configure the AP interface using systemd-networkd
  systemd.network.networks."30-wifi-ap" = {
    matchConfig.Name = interface;
    networkConfig.Bridge = "br-iot";
  };
}
