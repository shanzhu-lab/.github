{
  description = "The shared CI of the shanzhu-lab repositories";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
    }:
    let
      inherit (nixpkgs) lib;
      forAllSystems =
        f:
        lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (
          system: f nixpkgs.legacyPackages.${system}
        );
      treefmt =
        pkgs:
        treefmt-nix.lib.evalModule pkgs {
          projectRootFile = "flake.nix";
          programs = {
            nixfmt.enable = true;
            taplo.enable = true;
            dprint = {
              enable = true;
              includes = [
                "*.md"
                "*.json"
                "*.yaml"
                "*.yml"
              ];
              settings = {
                markdown.textWrap = "maintain";
                plugins = pkgs.dprint-plugins.getPluginList (
                  plugins: with plugins; [
                    dprint-plugin-markdown
                    dprint-plugin-json
                    g-plane-pretty_yaml
                  ]
                );
              };
            };
          };
          settings.formatter.dprint.options = [ "--no-gitignore" ];
          settings.global.excludes = [
            "LICENSES/*"
            "LICENSE-*"
          ];
        };
    in
    {
      checks = forAllSystems (pkgs: {
        formatting = (treefmt pkgs).config.build.check self;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            (treefmt pkgs).config.build.wrapper
            prek
            typos
            reuse
            statix
            deadnix
            actionlint
            shellcheck
            zizmor
          ];
        };
      });

      formatter = forAllSystems (pkgs: (treefmt pkgs).config.build.wrapper);
    };
}
