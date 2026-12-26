{ pkgs, lib, ... }:

let
  avsmSkills = "${
    pkgs.fetchFromGitHub {
      owner = "avsm";
      repo = "ocaml-claude-marketplace";
      rev = "258d5756b0cc0af6f2bfe996daba334056a6c523";
      hash = "sha256-pJfahf0oHSvG50wuVojhkXqoaY6w+AsGYrCg3IL/qSA=";
    }
  }/plugins/ocaml-dev/skills";
  mattSkills = "${
    pkgs.fetchFromGitHub {
      owner = "mattpocock";
      repo = "skills";
      rev = "688f28b1fffc493a91d0d92f4a41ec1a8a853194";
      hash = "sha256-UxnLdzz4tYBNmHkEO561veiUpxpR4iMlgHQL5dLLuTw=";
    }
  }/skills";
in
{
  programs.claude-code = {
    enable = true;
    context = ../llm/global.md;
    skills = {
      simpl = ../llm/simpl.md;
      ocaml = ../llm/ocaml.md;
      review = ../llm/review.md;

      oxcaml = "${avsmSkills}/oxcaml";

      grill-me = "${mattSkills}/productivity/grill-me";
      grilling = "${mattSkills}/productivity/grilling"; # Used by grill-me
      diagnosing-bugs = "${mattSkills}/engineering/diagnosing-bugs";
    };
    settings = {
      model = "opus";
      disableBundledSkills = true;
      skillOverrides.diagnosing-bugs = "user-invocable-only";
      skipDangerousModePermissionPrompt = true;
      showClearContextOnPlanAccept = true;
      tui = "fullscreen";
      theme = "dark";
      statusLine = {
        type = "command";
        command = lib.getExe (
          pkgs.writeShellApplication {
            name = "claude-statusline";
            runtimeInputs = [
              pkgs.jq
              pkgs.coreutils
            ];
            text = builtins.readFile ../llm/statusline.sh;
          }
        );
      };
      attribution = {
        commit = "";
        pr = "";
      };
      env = {
        CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
        CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
        DISABLE_FEEDBACK_COMMAND = "1";
        CLAUDE_CODE_ATTRIBUTION_HEADER = "0";
      };
      autoCompactWindow = 1000000;
      cleanupPeriodDays = 7;
      skipWebFetchPreflight = true;
      syncClaudeAiSkills = false;
      syncClaudeAiPlugins = false;
      disableRemoteControl = true;
      disableDeepLinkRegistration = true;
      sandbox = {
        enabled = true;
        autoAllowBashIfSandboxed = true;
        allowUnsandboxedCommands = false;
        failIfUnavailable = true;
        excludedCommands = [ "docker" ];
      };
      permissions = {
        blockWritesOutsideWorkingDirectories = true;
        ask = [ "Bash(git push:*)" ];
        deny = [
          "Read(./.env)"
          "Read(./.env.*)"
          "Read(**/secrets/**)"
          "Read(~/.ssh/**)"
          "Read(~/.aws/**)"
          "Read(~/.config/gh/**)"
          "Read(~/.claude/.credentials.json)"
          "Bash(sudo:*)"
          "Bash(git push --force:*)"
          "Bash(git reset --hard:*)"
        ];
      };
    };
  };

  programs.pi-coding-agent = {
    enable = true;
    context = ../llm/global.md;

    settings = {
      skills = [ "~/.claude/skills" ];
      theme = "dark";
      defaultProvider = "fireworks";
      defaultModel = "accounts/fireworks/models/glm-5p2";
      defaultThinkingLevel = "medium";
      retry = {
        enabled = true;
        maxRetries = 3;
      };
      packages = [
        "npm:pi-render-cache"
        "npm:@juicesharp/rpiv-ask-user-question"
        # "npm:@tintinweb/pi-subagents"
        # "npm:pi-web-access"
      ];
    };
  };
}
