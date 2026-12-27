{
  services.adguardhome = {
    enable = true;
    openFirewall = true; # Opens port 53 (DNS) and 3000 (Initial Setup UI) automatically
    allowDHCP = true;
  };

  # Optional: Open additional ports if you change the Web UI port to 80/8080 during setup
  networking.firewall = {
    allowedTCPPorts = [ 81 8080 53 ];
    allowedUDPPorts = [ 67 53 ];
  };
}
