{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.nix.registryModule;
in {
  options.nix.registryModule = {
    # Control option to activate or deactivate registry compilation
    enable = mkEnableOption "the generic flake registry file generator";

    # The registry options structural schema 
    registry = mkOption {
      type = types.attrsOf (types.submodule ({ name, ... }: {
        options = {
          from = mkOption { type = types.attrs; };
          to = mkOption { type = types.attrs; };
          exact = mkOption { type = types.bool; default = true; };
        };
      }));
      default = {};
      description = "A generic flake registry declaration.";
    };

    # The final output package containing the compiled registry.json
    outputFile = mkOption {
      type = types.nullOr types.package;
      default = null;
      readOnly = true;
      description = "The compiled registry.json store path. Returns null if disabled.";
    };
  };

  # Use mkIf logic to dynamically control evaluation outputs
  config = mkIf cfg.enable {
    nix.registryModule.outputFile = pkgs.writeText "registry.json" (builtins.toJSON {
      version = 2;
      flakes = mapAttrsToList (n: v: { inherit (v) from to exact; }) cfg.registry;
    });
  };
}
