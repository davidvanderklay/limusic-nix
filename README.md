# limusic-nix

Nix packaging for the official Limusic Linux AppImage.

| Package | Version | Command |
| --- | --- | --- |
| `limusic` (default) | Latest stable release | `limusic` |
| `limusic-beta` | Limusic 2.0 beta, the native rewrite | `limusic-beta` |

Run either one directly:

```bash
nix run github:davidvanderklay/limusic-nix
nix run github:davidvanderklay/limusic-nix#limusic-beta
```

Use it as a flake input:

```nix
limusic = {
  url = "github:davidvanderklay/limusic-nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Then install the one you want, or both:

```nix
environment.systemPackages = [
  inputs.limusic.packages.${pkgs.stdenv.hostPlatform.system}.limusic
  inputs.limusic.packages.${pkgs.stdenv.hostPlatform.system}.limusic-beta
];
```

Both use the same Limusic profile (library, accounts and settings), so quit one before opening the other.

The update workflow checks Limusic releases every six hours, updates the version and hash, runs `nix flake check`, and opens and auto-merges a pull request when a new AppImage is available. `limusic-beta` is pinned in `package-beta.nix` and updated by hand.
