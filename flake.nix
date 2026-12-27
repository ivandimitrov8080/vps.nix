{
  outputs =
    { self, ... }@inp:
    let
      inputs = import ./.tack { overrides = inp.tackOverrides or { }; };
      system = "x86_64-linux";
      pkgs = import inputs.nixpkgs { inherit system; };
      host = inputs.nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          inputs.vpsadminos.nixosConfigurations.containerUnstable
          ./configuration.nix
        ];
      };
    in
    {
      nixosConfigurations.default = host;
      nixosConfigurations.vpsfree = host;

      checks.${system}.default = import ./test { inherit inputs; };
      devShells.${system}.default = import ./devshell.nix { inherit inputs system self; };
      packages.${system} = {
        mautrix-telegram = pkgs.mautrix-telegram.override { withGoolm = true; };
        mautrix-whatsapp = pkgs.mautrix-whatsapp.override { withGoolm = true; };
      };
    };
}
