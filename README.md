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

## Caveats

Apps installed through [`mas`](https://github.com/mas-cli/mas)
(e.g., LINE) require an App Store account. Their versions are
outside the Nix closure, so neither `dot-diff` nor `dot-rollback`
covers them. Manage App Store updates separately.

## Author

Takuto Oishi (a.k.a. tarte)

## License

[MIT](LICENSE)
