{
  description = "Vaultwarden as an independent HaNix application";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      package = pkgs.vaultwarden;
    in {
      packages.${system}.default = package;
      nixosModules.default = ./vaultwarden.nix;
      hanixApps.vaultwarden = {
        schemaVersion = 1;
        appId = "hanix.vaultwarden";
        instanceId = "vaultwarden";
        version = package.version;
        systems = [ system ];
        capabilities = { web = true; sso = false; storage = true; vip = true; };
        module = self.nixosModules.default;
        inherit package;
        units = [ "vaultwarden.service" ];
        mainUnit = "vaultwarden.service";
        port = 8222;
        readiness = "http";
        readinessPath = "/alive";
        startupTimeout = 90;
        shutdownTimeout = 45;
        resources = { cpuShares = 50; memoryBytes = 268435456; };
        dependencies = [ ];
        storage = [ "/srv/hanix/apps/vaultwarden" ];
      };
      checks.${system}.application = pkgs.runCommand "hanix-vaultwarden-contract" { } ''
        test -e ${package}/bin/vaultwarden
        test '${package.version}' = 1.37.5
        test -f ${./vaultwarden.nix}
        touch "$out"
      '';
    };
}
