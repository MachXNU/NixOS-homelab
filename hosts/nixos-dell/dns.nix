{
  services.coredns = {
    enable = true;

    config = ''
      .:53 {
        bind 192.168.200.216

        hosts {
          192.168.200.3 homeassistant.home.arpa
          fallthrough
        }

        forward . 192.168.200.1
        cache 300
        errors
      }
    '';
  };
}
