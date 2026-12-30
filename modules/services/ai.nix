# Nothing here starts at boot, see the end of the file.
{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  comfyui = inputs.nixified-ai.packages.${pkgs.stdenv.hostPlatform.system}.comfyui-nvidia;
in
{
  # Hermes Agent
  services.hermes-agent = {
    enable = false;
    container = {
      enable = true;
      backend = "podman";
      extraOptions = [
        "--gpus"
        "all"
      ];
    };
    stateDir = "/extra/hermes/state";
    workingDirectory = "/extra/hermes/workspace";
    addToSystemPackages = true;
    settings = {
      model = {
        base_url = "http://localhost:11434/v1";
        default = "hf.co/mradermacher/Huihui-NVIDIA-Nemotron-Nano-9B-v2-abliterated-i1-GGUF:Q4_K_M";
      };
      terminal = {
        cwd = "/extra/hermes/workspace";
        backend = "local";
      };
    };
    environment = {
      OLLAMA_CONTEXT_LENGTH = "32768";
    };
  };
  systemd.tmpfiles.rules = [
    "d /extra/hermes/state 0755 hermes hermes -"
    "d /extra/hermes/workspace 0755 hermes hermes -"
  ];
  # ComfyUI
  services.comfyui = {
    enable = false;
    package = comfyui;
    host = "0.0.0.0";
    customNodes = with comfyui.pkgs; [
      comfyui-gguf
      comfyui-impact-pack
      comfyui-easy-use
    ];
  };
  # SillyTavern
  services.sillytavern = {
    enable = true;
    port = 8045;
  };
  # OpenWeb-UI
  services.open-webui = {
    enable = true;
    stateDir = "/var/lib/open-webui";
    port = 6967;
    package = pkgs.unstable.open-webui;
    environment = {
      ENABLE_IMAGE_GENERATION = "True";
      ENABLE_WEB_SEARCH = "True";
      USER_PERMISSIONS_CHAT_FILE_UPLOAD = "True";
      ENABLE_MEMORIES = "True";
      DATA_DIR = "/var/lib/open-webui";
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
    };
  };
  # Ollama
  services.ollama = {
    enable = true;
    models = "/mnt/AI/ollama/models"; # Model Directory
    syncModels = false;
    environmentVariables = {
      OLLAMA_MODELS = "/mnt/AI/ollama/models"; # Model Directory (Env. Variable)
      CUDA_MODULE_LOADING = "LAZY"; # Helps with VRAM (Grok Suggestion)
    };
    package = pkgs.unstable.ollama-cuda; # As opposed to 'pkgs.ollama-cuda'.
  };
  # Simple Ollama Web UI
  services.nextjs-ollama-llm-ui = {
    enable = true;
  };
  # Do not start any of these at boot.
  systemd.services =
    lib.genAttrs
      [
        "ollama"
        "nextjs-ollama-llm-ui"
        "ollama-model-loader"
        "open-webui"
        "sillytavern"
        "comfyui"
        "hermes-agent"
      ]
      (_: {
        wantedBy = lib.mkForce [ ];
      });
}
