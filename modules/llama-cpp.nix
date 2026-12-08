# llama.cpp CLI and server (llama-cli, llama-server, ...), built with CUDA.
# Separate from LM Studio, which downloads its own llama.cpp runtime.
{
  flake.nixosModules.llamaCpp =
    { pkgs, ... }:
    {
      environment.systemPackages = [ (pkgs.llama-cpp.override { cudaSupport = true; }) ];
    };
}
