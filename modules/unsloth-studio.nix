# Unsloth Studio: web UI to run and fine-tune LLMs, from the official Docker
# image (its curl installer builds a pip venv, which doesn't suit NixOS).
# Off by default: `sudo systemctl start docker-unsloth-studio`, then
# http://localhost:8000.
{
  flake.nixosModules.unslothStudio = {
    # Lets containers use the GPU through CDI (`--device=nvidia.com/gpu=all`).
    hardware.nvidia-container-toolkit.enable = true;

    virtualisation.oci-containers.backend = "docker";
    virtualisation.oci-containers.containers.unsloth-studio = {
      # shortcut: unpinned tag, so each pull may change versions; pin a tag if one breaks.
      image = "unsloth/unsloth:latest";
      autoStart = false;
      ports = [ "127.0.0.1:8000:8000" ];
      volumes = [ "/var/lib/unsloth-studio:/workspace/work" ];
      extraOptions = [ "--device=nvidia.com/gpu=all" ];
    };
  };
}
