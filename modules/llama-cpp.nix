# llama.cpp CLI and server (llama-cli, llama-server, ...), built with CUDA.
# Separate from LM Studio, which downloads its own llama.cpp runtime.
{ inputs, ... }:

{
  flake.nixosModules.llamaCpp =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        # Stable lags upstream and misses new model architectures (e.g. Qwen4's qwen4exp).
        # Imported rather than legacyPackages so it inherits allowUnfree (CUDA).
        (
          (import inputs.nixpkgs-unstable {
            inherit (pkgs.stdenv.hostPlatform) system;
            inherit (pkgs) config;
          }).llama-cpp.override
            { cudaSupport = true; }
        )
      ];
    };
}
