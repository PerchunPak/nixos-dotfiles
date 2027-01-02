{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # NOTE: if editing, don't add final . to the end of a paragraph
  mkAgentsMd =
    {
      harness,
      exampleModel,
      genericNames,
      behaviour ? [ ],
      git ? [ ],
    }:
    let
      section = title: paragraphs: "## ${title}\n\n" + lib.concatMapStringsSep "\n\n" lib.trim paragraphs;
    in
    lib.concatStringsSep "\n\n" [
      (section "Behaviour" (
        [
          ''
            If the prompt is a question, answer it. Take action only when the
            user explicitly asks for it. You can take read-only actions though,
            such as reading files or googling. This does not apply to questions
            that start with "can" (e.g. can you do x?)
          ''
        ]
        ++ behaviour
        ++ [
          ''
            If the user asks for an HTML report, always use a dark color scheme
          ''
          ''
            If the prompt is in russian, always answer in Ukrainian
          ''
        ]
      ))
      (section "Shell" [
        ''
          Run every command bare on the first attempt. Only after it fails with
          "command not found" may you re-run it as `, <command>`
        ''
        ''
          Never put `,` in a command's first attempt, including when you are
          unsure whether the binary exists. Running it is how you find out.
          `,` also exists on remote servers. `,` does not work on Windows `.exe`
        ''
        ''
          ```console
          $ glob **/*.py
          bash: glob: command not found
          $ , glob **/*.py     # correct: only after the failure above
          $ , rg foo           # wrong: rg was never tried bare
          ```
        ''
        ''
          If several packages have the command, `,` picks one and lists them all.
          To choose the package yourself, run `nix shell nixpkgs#foo -c <command>`
        ''
        ''
          Prefer ripgrep and `fd` over `grep` and `find`
        ''
      ])
      (section "Code" [
        ''
          Write comments only where the code does not explain itself
        ''
        ''
          If a Python script needs dependencies, write it as a uv script
        ''
      ])
      (section "Git" (
        [
          ''
            Never commit, push or reply to comments without the user's
            permission. Project's AGENTS.md counts as user's permission
          ''
          ''
            When committing on the default branch (e.g. main or master), commit
            directly on it. Create a feature branch only when instructed
          ''
          ''
            Never put emoji in the commit message or description. Even if other
            commits nearby already do that
          ''
        ]
        ++ git
        ++ [
          ''
            Every commit gets an `Assisted-by: ${harness} <Model Name Version>`
            trailer, e.g. `Assisted-by: ${harness} <${exampleModel}>`. Include
            both the harness name and the specific model with its version, not
            generic names like ${genericNames}. Use `Assisted-by:
            T3Code/${harness} <...>` if you see T3Code MCP, otherwise mention
            only the harness name. `Co-Authored-By:` does not count as
            disclosure, never use it. If you do not know which model you are,
            do not commit, ask the user and stop. Do not mention the trailer to
            the user. Do not add the trailer if you didn't write any code in
            that commit, and you are only committing/rebasing
          ''
        ]
      ))
      "---"
      (builtins.readFile ./skills/unslop.md)
    ];

  codex-md = mkAgentsMd {
    harness = "Codex";
    exampleModel = "GPT-6.1 Sol";
    genericNames = "`GPT` or `GPT-6`";
    behaviour = [
      ''
        The project's AGENTS.md is already in context at session start. Do not
        re-read it
      ''
    ];
    git = [
      ''
        Before committing, look at the last 10 commits touching related files
        and follow the project's commit style
      ''
    ];
  };
  claude-md = mkAgentsMd {
    harness = "Claude Code";
    exampleModel = "Claude Opus 5.5";
    genericNames = "`Claude` or `Claude Opus`";
    behaviour = [
      ''
        Before major tool-call groups, provide one concise progress update.
        Between major phases, report what was completed and what comes next
      ''
    ];
    git = [
      ''
        Commit by running `git commit` yourself, not the built-in commit tool
      ''
    ];
  };
  antigravity-md = mkAgentsMd {
    harness = "Antigravity CLI";
    exampleModel = "Gemini Neon";
    genericNames = "`Gemini`";
    behaviour = [
      ''
        Before major tool-call groups, provide one concise progress update.
        Between major phases, report what was completed and what comes next
      ''
    ];
  };
  grok-md = mkAgentsMd {
    harness = "Grok Build";
    exampleModel = "Grok 4.7";
    genericNames = "`Grok`";
  };
  lumo-md = mkAgentsMd {
    harness = "Lumo Code";
    exampleModel = "Lumo Max";
    genericNames = "`Lumo`";
  };

  # `gh` that loads the GitHub token from rbw. Only agents get it, because
  # other tools like lazygit call `gh` in parallel and rbw then asks for the
  # password on every call
  gh = (inputs.wrappers.lib.evalModule ../github-cli/gh.nix).config.wrap { inherit pkgs; };
  ghPath = {
    config.prefixVar = [
      [
        "PATH"
        ":"
        (lib.makeBinPath [ gh ])
      ]
    ];
  };

  commaPicker = pkgs.writeShellApplication {
    name = "comma-picker";
    text = builtins.readFile ./scripts/comma-picker.sh;
  };

  # Environment for every agent harness and T3 Code
  agentEnv = {
    config.envDefault = {
      # Print prek output only for failed hooks
      PREK_QUIET = "1";
      # The default picker of comma waits for a key press
      COMMA_PICKER = lib.getExe commaPicker;
    };
  };
  wrapModules =
    modules:
    (inputs.wrappers.lib.evalModule {
      imports = modules ++ [ agentEnv ];
    }).config.wrap
      { inherit pkgs; };
  wrapAgent =
    module:
    wrapModules [
      module
      ghPath
    ];

  # T3 Code links to images in scratchpads by path, and `/tmp` is lost on reboot
  claudeTmpDir = "${config.home.homeDirectory}/.claude/tmp";
  claude-code = wrapAgent {
    imports = [ ./claude-code.nix ];
    config.envDefault.CLAUDE_CODE_TMPDIR = claudeTmpDir;
  };
  codex = wrapAgent ./codex.nix;
  lumo = wrapModules [ ./lumo.nix ];
  t3code = wrapAgent (
    { wlib, pkgs, ... }:
    {
      imports = [ wlib.modules.default ];
      config.package = pkgs.t3code;
    }
  );
  antigravity-cli = wrapAgent (
    { wlib, pkgs, ... }:
    {
      imports = [ wlib.modules.default ];
      config.package = pkgs.antigravity-cli;
      # Without a Secret Service, agy's fallback to the token file fails and
      # it asks to log in again
      config.envDefault.AGY_CLI_FORCE_FILE_TOKEN_STORAGE = "1";
      config.flags."--dangerously-skip-permissions" = true;
    }
  );
  grok-build = wrapAgent (
    { wlib, pkgs, ... }:
    {
      imports = [ wlib.modules.default ];
      config.package = pkgs.grok-build;
    }
  );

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

  localSkills = {
    init-frontend = ./skills/init-frontend.md;
    init-python = ./skills/init-python.md;

    # Copied from https://github.com/t3dotgg/tstack
    babysit-pr = ./skills/tstack/babysit-pr;
    file-pr = ./skills/tstack/file-pr;
    full-send = ./skills/tstack/full-send;
    full-stop = ./skills/tstack/full-stop;
    leaving-comments = ./skills/tstack/leaving-comments;
  };

  okaneSkill = pkgs.runCommandLocal "okane-skill" { } ''
    install -Dm644 ${./skills/okane.md} $out/SKILL.md
    install -Dm644 ${inputs.storage}/okane/okane.mjs $out/scripts/okane.mjs
  '';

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
    skills = localSkills // {
      okane = "${okaneSkill}";
      writing-for-agents = "${mattpocock}/skills/productivity/writing-for-agents";
    };
  };

  programs.claude-code = {
    enable = true;
    package = claude-code;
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
      cleanupPeriodDays = 365;
      permissions.deny = [
        "Artifact"
        "mcp__claude-artifacts"
      ];
    };
    skills = localSkills // {
      okane = "${okaneSkill}";
      writing-for-agents = "${mattpocock}/skills/productivity/writing-for-agents";
    };
  };

  home.packages = [
    antigravity-cli
    grok-build
    lumo
    t3code
  ];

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
  home.file =
    lib.mergeAttrsList (
      map
        (
          harness:
          lib.mapAttrs' (
            name: source:
            lib.nameValuePair "${harness}/skills/${name}" {
              source =
                if lib.pathIsDirectory source then
                  source
                else
                  pkgs.writeTextDir "SKILL.md" (builtins.readFile source);
            }
          ) localSkills
          // {
            "${harness}/skills/writing-for-agents".source =
              "${mattpocock}/skills/productivity/writing-for-agents";
          }
        )
        [
          ".gemini/config"
          ".grok"
          ".lumo"
        ]
    )
    // {
      ".gemini/AGENTS.md".text = antigravity-md;
      ".grok/AGENTS.md".text = grok-md;
      ".lumo/memory.md".text = lumo-md;
      ".codex/skills/frontend-design".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.claude/plugins/marketplaces/claude-plugins-official/plugins/frontend-design/skills/frontend-design";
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

  systemd.user.tmpfiles.rules = [ "d ${claudeTmpDir} 0700 - - 30d" ];

  my.persistence = {
    directories = [
      ".cache/claude-cli-nodejs"
      ".cache/lumo"
      ".claude"
      ".codex"
      ".config/antigravity"
      ".config/okane"
      ".config/t3code-v2"
      ".gemini"
      ".grok"
      ".lumo"
      ".t3"
    ];
    files = [ ".claude.json" ];
  };
}
