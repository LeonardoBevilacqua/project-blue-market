{
  description = "Notion Market Importer Web server";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    appName = "notion-market-importer";
    forAllSystems = nixpkgs.lib.genAttrs [
      "x86_64-linux"
      "aarch64-darwin"
    ];
  in {
    packages = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      serverScript = pkgs.writeShellApplication {
        name = appName;
        runtimeInputs = [pkgs.nodejs_22];
        text = ''exec node "${./main.js}" "$@"'';
      };
    in {
      default = serverScript;
      server = serverScript;
    });

    apps = forAllSystems (system: {
      default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/${appName}";
      };
    });
  };
}
