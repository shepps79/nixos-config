{
  description = "Richard's NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    import-tree.url = "github:vic/import-tree";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
    herdr.url = "github:herdrdev/herdr";
    herdr.inputs.nixpkgs.follows = "nixpkgs-unstable";
    herdr.inputs.rust-overlay.follows = "rust-overlay";
    # Pinned to a release tag; bin/update bumps it.
    aspire.url = "github:microsoft/aspire/v17.0.1";
    aspire.inputs.nixpkgs.follows = "nixpkgs";
    nvm.url = "github:nvm-sh/nvm";
    nvm.flake = false;
    # Pinned to a release tag; bin/update bumps it. Tracking master rebuilt omp from source on every update.
    omp.url = "github:can1357/oh-my-pi/v19.4.11";
    # Pinned to a release tag; bin/update bumps it. nixpkgs lags upstream on new model support.
    llama-cpp.url = "github:ggml-org/llama.cpp/v1.1.1";
    llama-cpp.inputs.nixpkgs.follows = "nixpkgs-unstable";
    # Pinned to a release tag; bin/update bumps it. Not in nixpkgs, so the upstream AppImage.
    orca.url = "file+https://github.com/stablyai/orca/releases/download/v1.4.304/orca-linux.AppImage";
    orca.flake = false;
    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
  };

  # Dendritic: every .nix file under ./modules is a flake-parts module, loaded
  # automatically. Paths with a component starting with `_` are skipped, which
  # is how plain NixOS modules (hardware-configuration) live in the tree.
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
