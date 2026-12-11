{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  comma-skill = ''
    Run every command bare on the first attempt. Only after it fails with
    "command not found" may you re-run it as `, <command>`.

    Never put `,` in a command's first attempt, including when you are unsure
    whether the binary exists. Running it is how you find out.

    $ glob **/*.py
    bash: glob: command not found
    $ , glob **/*.py     # correct: only after the failure above
    $ , rg foo           # wrong: rg was never tried bare

    NOTE: `,` also exists on remote servers
  '';
  common-agents-md = ''
    If user asks for an HTML report, always use dark scheme.

    If prompt is a question, answer it. Do not decide to do action unless user
    explicitly asks to.

    Prefer to use ripgrep and `fd` over usual UNIX `grep` and `find`.

    Do not add unnecessary and obvious comments in code.

    If user asks you to commit, and the current branch is the default one (e.g.
    main or master), commit directly on this branch. Do not create a feature
    branch unless instructed otherwise.

    If you want to write a Python script and need dependencies, create a uv
    script.

    Never commit, push or reply to comments without permission
  '';
  codex-md = ''
    ${comma-skill}

    If user asked to commit changes, first look at last 10 commits for related
    files to see the project's commit style. Always add an `Assisted-by: Codex
    <Model Name Version>` trailer. Example: `Assisted-by: Codex <GPT-6.1 Sol>`.
    Never use `Co-Authored-By:`, it does not count as disclosure. Include both
    the tool name and the specific model with its version, do not write generic
    names like `GPT` or `GPT-6`. If you do not know which model you are, do not
    commit, mention it to the user and stop. Do not tell user that you used
    that trailer. In the PR description, never add `Assisted-by`.

    Do not re-read project's AGENTS.md if it is already in the context. It is
    already in the context at the start of the session.

    ${common-agents-md}

    ---

    ${builtins.readFile ./unslop.md}
  '';
  claude-md = ''
    NEVER spawn agents unless the user asks to.

    Before major tool-call groups, provide one concise progress update. Between
    major phases, report what was completed and what comes next. Do not expose
    private chain-of-thought or narrate routine commands.

    ${comma-skill}

    If user asked to commit changes, always add an `Assisted-by: Claude Code
    <Model Name Version>` trailer. Example: `Assisted-by: Claude Code <Claude
    Opus 5.5>`. Never use `Co-Authored-By:`, it does not count as disclosure.
    Include both the tool name and the specific model with its version, do not
    write generic names like `Claude` or `Claude Opus`. If you do not know
    which model you are, do not commit, mention it to the user and stop. Do not
    tell user that you used that trailer. In the PR description, never add
    `Assisted-by` or `Generated with Claude Code`.

    Do not use built-in commit tool, always invoke `git commit` manually.

    NEVER use Claude artifacts.
    ${common-agents-md}

    ---

    ${builtins.readFile ./unslop.md}
  '';
  grok-md = ''
    ${comma-skill}

    If user asked to commit changes, always add an `Assisted-by: Grok Build
    <Model Name Version>` trailer. Example: `Assisted-by: Grok Build <Grok
    4.7>`. Never use `Co-Authored-By:`, it does not count as disclosure.
    Include both the tool name and the specific model with its version, do not
    write generic names like `Grok`. If you do not know which model you are, do
    not commit, mention it to the user and stop. Do not tell user that you used
    that trailer. In the PR description, never add `Assisted-by`.

    ${common-agents-md}

    ---

    ${builtins.readFile ./unslop.md}
  '';

  wrapper = inputs.wrappers.lib.evalModule ./claude-code.nix;
  claude-code = wrapper.config.wrap { inherit pkgs; };
  codex = (inputs.wrappers.lib.evalModule ./codex.nix).config.wrap { inherit pkgs; };

  statusline = pkgs.writeShellScript "claude-statusline" ''
    input="$("${pkgs.coreutils}/bin/cat")"
    statusline_prefix="$(printf '%s' "$input" | "${pkgs.jq}/bin/jq" -r '
      def compact_home:
        . as $path
        | (env.HOME // "") as $home
        | if $path == "" then "?"
          elif $home != "" and $path == $home then "~"
          elif $home != "" and ($path | startswith($home + "/")) then "~" + ($path | ltrimstr($home))
          else $path
          end;

      (.model.display_name // .model.id // "unknown model" | tostring) as $model
      | (
          .effort.level?
          // .effortLevel?
          // .effort_level?
          // (if (.effort? | type) == "string" then .effort else "default" end)
          | tostring
        ) as $effort
      | ((.workspace.current_dir // .cwd // "") | tostring | compact_home) as $cwd
      | (
          .context_window.remaining_percentage
          // (if (.context_window.used_percentage? | type) == "number"
              then 100 - .context_window.used_percentage
              else null
              end)
        ) as $remaining
      | "\($model) \($effort) · \($cwd) · Context \(
          if ($remaining | type) == "number"
          then ($remaining | round | tostring)
          else "100"
          end
        )% left · "
    ' 2>/dev/null)"
    statusline_prefix="''${statusline_prefix:-unknown model default · ? · Context ?% left · }"
    transcript_path="$(printf '%s' "$input" | "${pkgs.jq}/bin/jq" -r '.transcript_path // empty')"

    if [ -n "$transcript_path" ] && [ -f "$transcript_path" ]; then
      # Subagent transcripts live in <session>/subagents/**/agent-<id>.jsonl.
      subagent_transcripts=()
      if [ -d "''${transcript_path%.jsonl}/subagents" ]; then
        mapfile -t subagent_transcripts < <(
          "${pkgs.findutils}/bin/find" "''${transcript_path%.jsonl}/subagents" \
            -type f -name 'agent-*.jsonl'
        )
      fi
      totals="$("${pkgs.jq}/bin/jq" -rs '
        # Claude Code writes one line per content block, each repeating the
        # response usage, so count every API response once.
        [ .[] | select(.type == "assistant" and (.message.usage? != null)) ]
        | unique_by(.message.id)
        | map(.message.usage)
        | {
            input: (map(
                (.input_tokens // 0)
                + (.cache_creation_input_tokens // 0)
              ) | add // 0),
            output: (map(.output_tokens // 0) | add // 0)
          }
        | "in \(.input | tostring | gsub("(?<=\\d)(?=(\\d{3})+$)"; " ")) · out \(.output | tostring | gsub("(?<=\\d)(?=(\\d{3})+$)"; " "))"
      ' "$transcript_path" "''${subagent_transcripts[@]}")"
    else
      totals='in 0 · out 0'
    fi

    printf '%s%s\n' "$statusline_prefix" "$totals"
  '';

  pstack = pkgs.fetchFromGitHub {
    owner = "michael-denyer";
    repo = "pstack-claude";
    rev = "c2ade4bba14fb4706857286afb5528bc2244bf44";
    hash = "sha256-e8I3TTf6JDHVc9FR+mz4AgKweEKqX8nJQ2b3uqz08Xw=";
  };
  mattpocock = pkgs.fetchFromGitHub {
    owner = "mattpocock";
    repo = "skills";
    rev = "6654f6b60cd9d5be8b54c6fafe44346dabeb3b76";
    hash = "sha256-N5tpUIHO2VFeJntBTl6/VLDIVpqoshwFxNJlfXXUwsQ=";
  };

  resetAiConfigs = pkgs.writeShellApplication {
    name = "reset-ai-configs";
    text = ''
      reset_config() {
        local source="$1"
        local target="$2"
        local temporary

        mkdir -p "$(dirname "$target")"
        temporary="$(mktemp "$(dirname "$target")/.config-reset.XXXXXX")"
        install -m 0600 "$source" "$temporary"
        mv -f "$temporary" "$target"
      }

      reset_config \
        ${lib.escapeShellArg config.home.file.".codex/config.toml".source} \
        ${lib.escapeShellArg "${config.home.homeDirectory}/.codex/config.toml"}
      reset_config \
        ${
          lib.escapeShellArg config.home.file."${config.home.homeDirectory}/.claude/settings.json".source
        } \
        ${lib.escapeShellArg "${config.home.homeDirectory}/.claude/settings.json"}
    '';
  };
in
{
  imports = [
    ./claude-usage.nix
  ];

  programs.codex = {
    enable = true;
    package = codex;
    settings = {
      model = "gpt-6.1-sol";
      model_reasoning_effort = "medium";
      service_tier = "default";
      apps.connector_openai_hotline.enabled = false;
      tui = {
        status_line = [
          "model-with-reasoning"
          "current-dir"
          "context-remaining"
          "five-hour-limit"
          "weekly-limit"
          "total-input-tokens"
          "total-output-tokens"
          "task-progress"
        ];
        status_line_use_colors = true;
      };
      notice.hide_rate_limit_model_nudge = true;
    };
    context = codex-md;
    skills = {
      writing-for-agents = "${mattpocock}/skills/productivity/writing-for-agents";
    };
  };

  programs.claude-code = {
    enable = true;
    package = claude-code;
    # gpt doesn't output thinking summaries without this
    context = claude-md;
    settings = {
      model = "opus";
      skipDangerousModePermissionPrompt = true;
      theme = "dark";
      effortLevel = "medium";
      statusLine = {
        type = "command";
        command = statusline;
      };
      autoMemoryEnabled = false;
      disableClaudeAiConnectors = true;
      awaySummaryEnabled = false;
      spinnerTipsEnabled = false;
    };
    skills = {
      writing-for-agents = "${mattpocock}/skills/productivity/writing-for-agents";
    };
  };

  home.packages = [
    pkgs.t3code
    pkgs.grok-build
  ];

  home.file.".grok/AGENTS.md".text = grok-md;

  home.sessionVariables = {
    GROK_CLAUDE_AGENTS_ENABLED = "false";
    GROK_CLAUDE_HOOKS_ENABLED = "false";
    GROK_CLAUDE_MCPS_ENABLED = "false";
    GROK_CLAUDE_RULES_ENABLED = "false";
    GROK_CLAUDE_SKILLS_ENABLED = "false";
    GROK_CLAUDE_SESSIONS_ENABLED = "false";
  };

  # Home Manager normally exposes generated settings as read-only store
  # symlinks. Replace those links with writable copies after activation, and
  # restore the declarative copies whenever the user manager starts.
  home.file = {
    ".codex/config.toml".force = true;
    "${config.home.homeDirectory}/.claude/settings.json".force = true;
  };

  home.activation.resetAiConfigs = inputs.home-manager.lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${lib.getExe resetAiConfigs}
  '';

  systemd.user.services.reset-ai-configs = {
    Unit.Description = "Restore declarative Codex and Claude Code settings";
    Service = {
      Type = "oneshot";
      ExecStart = lib.getExe resetAiConfigs;
    };
    Install.WantedBy = [ "default.target" ];
  };

  my.persistence = {
    directories = [
      ".cache/claude-cli-nodejs"
      ".claude"
      ".codex"
      ".grok"
      ".t3"
    ];
    files = [ ".claude.json" ];
  };
}
