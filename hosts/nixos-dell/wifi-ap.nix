_:

let
  ssid = "MyWiFi";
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
          wpaPassword = "change-this-password";
        };
      };
    };
  };

  # Configure the AP interface using systemd-networkd
  systemd.network.networks."30-wifi-ap" = {
    matchConfig.Name = interface;
    networkConfig.Bridge = "br-iot";
  };

  systemd.network.networks."25-iot-bridge" = {
    matchConfig.Name = "br-iot";
    networkConfig.ConfigureWithoutCarrier = true;
  };
}
