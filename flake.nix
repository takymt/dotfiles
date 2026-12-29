{
  description = "takymt's macOS environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    devenv.url = "github:cachix/devenv/latest";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    flake-parts = {
      url = "github:hercules-ci/flake-parts/main";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree/main";
    llm-agents = {
      url = "github:numtide/llm-agents.nix/main";
      # Following our nixpkgs would miss numtide's prebuilt packages.
      inputs.flake-parts.follows = "flake-parts";
    };
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    cursor-plugins = {
      url = "github:cursor/plugins/main";
      flake = false;
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
