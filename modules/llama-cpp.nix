# llama.cpp CLI and server (llama-cli, llama-server, ...), built with CUDA.
# Separate from LM Studio, which downloads its own llama.cpp runtime.
# From upstream's flake, not nixpkgs: new models (e.g. Qwen4) need releases nixpkgs hasn't packaged yet.
{ inputs, ... }:

{
  flake.nixosModules.llamaCpp =
    { pkgs, ... }:
    {
      environment.systemPackages = [ inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.cuda ];
    };
}
