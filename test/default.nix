{
  inputs,
  system ? "x86_64-linux",
}:
let
  pkgs = import inputs.nixpkgs { inherit system; };
in
pkgs.testers.runNixOSTest {
  defaults = ./module.nix;
  name = "integration-test";
  node = {
    pkgsReadOnly = false;
    specialArgs = { inherit inputs; };
  };
  containers = {

    dns = _: {
      custom = {
        dns = {
          servers = [ "127.0.0.1" ];
          unbound.enable = true;
          unbound.listen = [
            "192.168.1.1"
            "127.0.0.1"
          ];
          unbound.allow = [
            "192.168.1.0/24"
            "127.0.0.1/32"
          ];
        };
      };
      services.unbound.settings.server = {
        local-zone = [ "idimitrov.dev. redirect" ];
        local-data = [ ''"idimitrov.dev. A 37.205.13.29"'' ];
      };
      networking.firewall.enable = false;
    };

    vpsfree = { lib, ... }: {
      imports = [
        ../configuration.nix
      ];
      networking.interfaces.eth1.ipv4.addresses = [
        {
          address = "37.205.13.29";
          prefixLength = 32;
        }
      ];
      environment.etc."systemd/network/wg0.key".source = ./vpsfree.priv;
      networking = {
        nat.externalInterface = lib.mkForce "eth1";
        wireguard = {
          interfaces.wg0 = {
            peers = lib.mkForce [
              {
                name = "spoke";
                publicKey = builtins.readFile ./spoke.pub;
                allowedIPs = [ "10.0.0.2/32" ];
              }
            ];
          };
        };
      };
      system.activationScripts = {
        nginxCerts = lib.stringAfter [ "var" ] ''
          out=/var/lib/acme/idimitrov.dev
          mkdir -p $out
          cp ${./cert/key.pem} $out/key.pem
          cp ${./cert/cert.pem} $out/fullchain.pem
          chown -R acme:acme /var/lib/acme
        '';
      };
    };

    spoke = _: {
      environment.etc."systemd/network/wg0.key".source = ./spoke.priv;
      custom = {
        wireguard = {
          enable = true;
          killswitch = true;
          ips = [ "10.0.0.2/32" ];
          privateKeyFile = "/etc/systemd/network/wg0.key";
          peers = [
            {
              name = "vpsfree";
              publicKey = builtins.readFile ./vpsfree.pub;
              allowedIPs = [
                "0.0.0.0/0"
                "::/0"
              ];
              endpoint = "37.205.13.29:51820";
              persistentKeepalive = 7;
            }
          ];
        };
        dns = {
          servers = [ "10.0.0.1" ];
          killswitch.enable = true;
        };
      };
    };

    outsider = _: {
      custom = {
        dns = {
          servers = [ "192.168.1.1" ];
        };
      };
    };

    service = _: {
      networking.firewall.enable = false;
      services.nginx = {
        enable = true;
        virtualHosts."service" = {
          locations."/" = {
            extraConfig = ''
              default_type text/plain;
              return 200 "$remote_addr\n";
            '';
          };
        };
      };
    };
  };
  testScript = builtins.readFile ./script.py;
}
