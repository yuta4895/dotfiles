# Shared by every machine. Machine-specific bits (identity, runtimes) live in
# personal.nix / standalone.nix.
{ pkgs, config, ... }: {
  home.stateVersion = "25.11";

  home.sessionVariables = {
    LANG = "en_US.UTF-8";
  };

  home.packages = with pkgs; [
    ripgrep
    jq
    wget
    fd
    tree
    rsync
    neovim
    ghq
    just
    herdr

    luarocks

    tree-sitter
  ];

  programs.ssh = {
    enable = false;
    enableDefaultConfig = false;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "yuta4895";
        email = "127702675+yuta4895@users.noreply.github.com";
      };
      init.defaultBranch = "main";
      ghq = {
        root = "~/dev";
        user = "yuta4895";
      };
    };
  };

  programs.gh = {
    enable = true;
    settings = {
      prompt = "enabled";
      editor = "nvim";
      aliases = { co = "pr checkout"; };
    };
  };

  programs.lazygit = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.tmux = {
    enable = true;
    mouse = true;
    shortcut = "s";
    keyMode = "vi";
    extraConfig = builtins.readFile ../../config/tmux/tmux.conf;
  };

  programs.eza = {
    enable = true;
    enableZshIntegration = true;
    icons = "auto";
    git = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.zsh = {
    enable = true;
    shellAliases = {
      gs  = "git status";
      ga  = "git add";
      gaa = "git add -A";
      gc  = "git commit";
      gcm = "git commit -m";
      gp  = "git push";
      gl  = "git pull";
      gd  = "git diff";
      gds = "git diff --staged";
      gdh = "git diff HEAD";
      gsw = "git switch";
      gsc = "git switch -c";
      gb  = "git branch";
      glg  = "git log --oneline --graph";
      glga = "git log --oneline --graph --all";
    };
    profileExtra = ''
      # Apps relaunched by `brew upgrade` inherit brew's internal env; a stale
      # HOMEBREW_PATH makes `brew shellenv` a no-op, leaving brew off PATH.
      unset HOMEBREW_PATH
      eval "$(/opt/homebrew/bin/brew shellenv)"
      [[ -f ~/.zprofile.local ]] && source ~/.zprofile.local
    '';
    initContent = ''
      _fzf_compgen_path() {
        fd --hidden --follow --exclude ".git" . "$1"
      }
      _fzf_compgen_dir() {
        fd --type d --hidden --follow --exclude ".git" . "$1"
      }
      [[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
    '';
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "fd --strip-cwd-prefix --hidden --follow --exclude .git";
    defaultOptions = [
      "--style minimal"
      "--height 40%"
      "--tmux bottom,40%"
      "--layout reverse"
      "--border top"
    ];
    fileWidget = {
      command = "fd --strip-cwd-prefix --hidden --follow --exclude .git";
      options = [
        "--walker-skip .git,node_modules,target,venv,build,dist"
        "--preview 'bat -n --color=always {}'"
        "--bind 'ctrl-/:change-preview-window(down|hidden|)'"
      ];
    };
    changeDirWidget = {
      command = "fd --type d --strip-cwd-prefix --hidden --follow --exclude .git";
      options = [
        "--walker-skip .git,node_modules,target,venv,build,dist"
        "--preview 'tree -C {}'"
        "--bind 'ctrl-/:change-preview-window(down|hidden|)'"
      ];
    };
    historyWidget.options = [
      "--bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'"
      "--color header:italic"
      "--header 'Press CTRL-Y to copy command into clipboard'"
    ];
  };

  programs.bat = {
    enable = true;
  };

  programs.codex = {
    enable = true;
  };

  programs.k9s = {
    enable = true;
    settings.k9s = {
      refreshRate = 2;
      skipLatestRevCheck = true;
      noExitOnCtrlC = true;
      ui = {
        logoless = true;
        enableMouse = true;
      };
      logger = {
        tail = 500;
        buffer = 5000;
        sinceSeconds = 300;
      };
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      format = "$directory$git_branch$git_status$nix_shell$line_break$character";
      add_newline = true;
      palette = "gruvbox";

      directory = {
        style = "bold fg:dir_color";
        format = "[$path ]($style)";
        truncate_to_repo = false;
        substitutions = {
          "Documents" = "󰈙";
          "Downloads" = "";
          "Music" = "";
          "Pictures" = "";
        };
      };

      git_branch = {
        style = "fg:git_color";
        always_show_remote = true;
        symbol = "on  ";
        format = "[$symbol$branch(:$remote_branch)]($style)";
      };

      git_status = {
        style = "fg:git_color";
        format = '' [\($all_status$ahead_behind\) ]($style)'';
        ahead = "⇡\${count}";
        diverged = "⇕⇡\${ahead_count}⇣\${behind_count}";
        behind = "⇣\${count}";
        up_to_date = "✓";
      };

      nix_shell = {
        style = "fg:nix_color";
        symbol = "❄️ ";
        format = ''[via $symbol$state( \($name\))]($style) '';
      };

      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };

      palettes.nord = {
        dir_color = "#5E81AC";
        git_color = "#B48EAD";
        nix_color = "#5E81AC";
      };
      palettes.gruvbox = {
        dir_color = "#d79921";
        git_color = "#fe8019";
        nix_color = "#458588";
      };
    };
  };

  home.file.".editorconfig".source = ../../config/editorconfig/.editorconfig;

  xdg.configFile."wezterm".source = ../../config/wezterm;

  # Ghostty is installed via brew cask (nix-darwin) or manually on standalone
  # Macs. Out-of-store symlink so config edits apply on reload without a rebuild.
  xdg.configFile."ghostty".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/github.com/yuta4895/dotfiles/config/ghostty";

  # Zed: symlink individual files so Zed can still write prompts/ and other
  # generated state into ~/.config/zed/ without polluting the repo.
  xdg.configFile."zed/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/github.com/yuta4895/dotfiles/config/zed/settings.json";
  xdg.configFile."zed/keymap.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/github.com/yuta4895/dotfiles/config/zed/keymap.json";

  # lazy.nvim writes to the config dir (lazy-lock.json, plugin state), so it must be
  # a mutable out-of-store symlink rather than a read-only nix store path.
  # Requires this repo to be cloned at ~/dev/github.com/yuta4895 (use ghq).
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/github.com/yuta4895/dotfiles/config/nvim";

  # herdr writes logs alongside config.toml and can rewrite it itself
  # (e.g. `herdr config reset-keys`), so symlink just the file, out-of-store.
  xdg.configFile."herdr/config.toml".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dev/github.com/yuta4895/dotfiles/config/herdr/config.toml";
}
