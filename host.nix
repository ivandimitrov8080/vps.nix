{
  ...
}:
{
  imports = [
    ./sops.nix
    ./nginx.nix
    ./comms.nix
    ./mail.nix
    ./vpsadminos.nix
  ];

  meta = {
    host = {
      stateVersion = "26.05";
      publicAddress = "37.205.13.29";
    };
  };
  custom = {
    dns = {
      servers = [ "127.0.0.1" ];
      dnscrypt.enable = true;
      unbound.enable = true;
    };
  };
}
