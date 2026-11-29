{
  config,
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

  system.stateVersion = config.system.nixos.release;
  custom = {
    bingwp.enable = true;
    shells.enable = true;
    dns = {
      servers = [ "127.0.0.1" ];
      dnscrypt.enable = true;
      unbound.enable = true;
    };
  };
  services.unbound.settings.server = {
    local-zone = [ "idimitrov.dev. redirect" ];
    local-data = [ ''"idimitrov.dev. A 10.0.0.1"'' ];
  };
}
