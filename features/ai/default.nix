# AI assistants, agents and the credentials they need.
{ pkgs, user, ... }:
{
  local.secrets = {
    azure-openai-api-key-amsbench = {
      env = "AZURE_OPENAI_API_KEY_AMSBENCH";
      defaultFor = [ "AZURE_OPENAI_API_KEY" ];
    };
    azure-openai-api-key-jessupuse2codex = {
      env = "AZURE_OPENAI_API_KEY_JESSUPUSE2CODEX";
    };
  };

  home-manager.users.${user}.home.packages = with pkgs; [
    claude-code
    opencode # TUI
    oterm # Ollama terminal client
  ];

  homebrew = {
    brews = [
      "agent-browser"
      "beamivalice/tap/sushi"
      "espeak-ng"
      "ffmpeg"
      "incoai/tap/splash"
      "openspec"
      "opus"
      "portaudio"
      "rapid-mlx"
      "steipete/tap/codexbar"
    ];
    casks = [
      "block-goose"
      "codex"
      "copilot-cli"
      "incoai/tap/splash-app"
    ];
  };
}
