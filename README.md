# dotfiles

tarte's macOS dotfiles, managed with [nix-darwin](https://github.com/nix-darwin/nix-darwin) and [home-manager](https://github.com/nix-community/home-manager).

## Usage

The first time, with only Nix installed:

```sh
nix shell nixpkgs#devenv nixpkgs#git -c devenv shell -- dot-switch
```

After that:

```sh
devenv shell
dot-switch
```
