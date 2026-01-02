{ config, pkgs, lib, ... }:

let
  resurrectDirPath = "~/.config/tmux/resurrect";

  vimPluginFromGitHub = rev: ref: repo: pkgs.vimUtils.buildVimPlugin {
    pname = "${lib.strings.sanitizeDerivationName repo}";
    version = ref;
    src = builtins.fetchGit {
      url = "https://github.com/${repo}.git";
      rev = rev;
      ref = ref;
    };
  };
in
{
  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    pgks.docker
    pkgs.docker-compose-plugin
    pkgs.tmux
    pkgs.gitmux
    pkgs.lazygit
    pkgs.zsh
    pkgs.jq               # Json query / formatter
    pkgs.yq               # YAML query / formatter

    # Storage
    pkgs.rclone

    # Kubernetes
    pkgs.kubectl          # Kubernetes CLI
    pkgs.kubectx          # Kubernetes context
    pkgs.openshift        # OpenShift CLI
    pkgs.kubectl-cnpg     # Kubernetes CloudNativePG plugin
    pkgs.k9s              # kubernetes dashboard
    pkgs.stern            # Kubernetes log (combine pod logs)
    pkgs.kubernetes-helm
    pkgs.argocd
    pkgs.tbump
    pkgs.kind

    # You got to try this
    pkgs.tldr             # Better man packages
    pkgs.eza              # Better ls
    pkgs.duf              # Better diskspace information
    pkgs.bat              # The bat is better then cat
    pkgs.diff-so-fancy    # Diff, but then with colors
    pkgs.entr             # Watch a file, on change: do something
    pkgs.fzf              # Fuzzy file finder
    pkgs.procs            # ps, but then better
    pkgs.btop             # even better then procs
    pkgs.sd               # sed, but then easy
    pkgs.ddgr             # duck-duck-go...cli style
    pkgs.rbw              # Bitwarden client
    pkgs.pinentry-tty

    # Engineering
    pkgs.git-trim         # remove merged branches
    pkgs.jira-cli-go      # jira cli
    pkgs.awscli2          # aws cli
    pkgs.opentofu         # terraform alternative
    pkgs.terragrunt       # terragrunt terraform wrapper
    pkgs.claude-code

    # Python
    pkgs.ruff
    pkgs.pyright

    # AI
    pkgs.aider-chat

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/adm-vdbeemtm/etc/profile.d/hm-session-vars.sh
  #
#  home.sessionVariables = {
#    EDITOR = "nvim";
#  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    # Enable for your shell:
    enableZshIntegration = true;
  };

  programs.tmux = {
    enable = true;

    shortcut = "t";
    # aggressiveResize = true; -- Disabled to be iTerm-friendly
    baseIndex = 1;
    newSession = true;
    # Stop tmux+escape craziness.
    escapeTime = 0;
    # Force tmux to use /tmp for sockets (WSL2 compat)
    #secureSocket = false;
    terminal = "tmux-256color";

    plugins = with pkgs.tmuxPlugins; [
      # {
      #   plugin = tokyo-night-tmux;
      # }
      {
        plugin = catppuccin;
        extraConfig = ''
          set -g @catppuccin_flavor "mocha"
          set -g @catppuccin_window_status_style "rounded"
          set -g @catppuccin_window_text " #W"
          set -g @catppuccin_window_current_text " #W"
        '';
      }
      sensible
      {
        plugin = resurrect;
        extraConfig = ''
          # Based on https://github.com/p3t33/nixos_flake/blob/master/modules/home-manager/tmux.nix
          set -g @resurrect-strategy-nvim 'session'
          set -g @resurrect-strategy-vim 'session'

          set -g @resurrect-capture-pane-contents 'on'
          set -g @resurrect-dir ${resurrectDirPath}
          set -g @resurrect-hook-post-save-all 'sed -i -E "s|(pane.*nvim\s*:)[^;]+;.*\s([^ ]+)$|\1nvim \2|" ${resurrectDirPath}/last'
        '';
      }
      {
        plugin = continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
        '';
      }
      copycat
      yank
      open
    ];

    extraConfig = ''
      set -g mouse on

      set -g allow-passthrough on

      # Set scrollback buffer to 10000
      set -g history-limit 10000

      # set base index of session and window to 1 
      set -g base-index 1
      setw -g pane-base-index 1

      # Automatically set window title
      set-window-option -g automatic-rename on
      set-option -g set-titles on

      # window splits
      bind-key v split-window -h
      bind-key s split-window -v

      # Display panes for 800ms when hitting CTRL+B q
      set -g display-panes-time 3000

      # resizing panes
      bind-key - resize-pane -U 5
      bind-key + resize-pane -D 5
      bind-key < resize-pane -L 5
      bind-key > resize-pane -R 5

      # Use Shift-arrow keys without prefix key to switch panes
      bind -n S-Left select-pane -L
      bind -n S-Right select-pane -R
      bind -n S-Up select-pane -U
      bind -n S-Down select-pane -D

      # Shift arrow to switch windows
      bind -n M-Left  previous-window
      bind -n M-Right next-window

      # No delay for escape key press
      set -sg escape-time 0

      # Reload tmux config
      bind r source-file ~/.tmux.conf

      # Remove SSH_AUTH_SOCK to disable auto-resetting of Tmux variable
      if-shell -b '[ $(grep SSH_AUTH_SOCK ~/.ssh/rc) == "" ]' {
        set -g update-environment "DISPLAY SSH_ASKPASS SSH_AGENT_PID \
                                  SSH_CONNECTION WINDOWID XAUTHORITY"

        # Use a symlink to look up SSH authentication
        setenv -g SSH_AUTH_SOCK $HOME/.ssh/ssh_auth_sock
      }

      set -g default-command ~/.nix-profile/bin/zsh
      set -g default-shell ~/.nix-profile/bin/zsh

      # Beautifull status line:
      set -g status-right-length 100
      set -g status-left-length 100
      set -g status-left ""
      set -g status-right "#{E:@catppuccin_status_gitmux}"
      set -agF status-right "#{E:@catppuccin_status_application}"

      set -ga terminal-overrides ",*256col*:Tc"
      #set -ga terminal-overrides '*:Ss=\E[%p1%d q:Se=\E[ q'
      set-environment -g COLORTERM "truecolor"

      # Mouse works as expected
      #set-option -g mouse on
      # easy-to-remember split pane commands
      #bind | split-window -h -c "#{pane_current_path}"
      #bind - split-window -v -c "#{pane_current_path}"
      #bind c new-window -c "#{pane_current_path}"
    '';
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.zsh = {
    enable = true;
    autosuggestion = {
        enable = true;
    };
    shellAliases = {
      c = "kubectx";
      k = "kubectl";
      kc = "kubectl cnpg";
      n = "kubens";
    };
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
        "npm"
        "history"
        "node"
        "kubectl"
        "rbw"     # Bitwarden
        "oc"      # Openshift
        "ssh-agent"
      ];
    };
  };

  #programs.zsh.initContent = "";

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    extraPackages = with pkgs; [
      # LazyVim
      lua-language-server
      stylua
      # Telescope
      ripgrep

      # LSP Helm
      helm-ls

      # LSP Ansible
      ansible-language-server
      ansible-lint

      # Python
      pyright
      ruff

      # Docker
      hadolint

      # SQL
      sqlfluff

      # YAML
      yaml-language-server
      vue-language-server

      fzf
    ];

    plugins = with pkgs.vimPlugins; [
      lazy-nvim
    ];

    extraLuaConfig =
      let
        plugins = with pkgs.vimPlugins; [
          # LazyVim
          claudecode-nvim
          LazyVim
          bufferline-nvim
          cmp-buffer
          cmp-nvim-lsp
          cmp-path
          cmp_luasnip
          conform-nvim
          dashboard-nvim
          dressing-nvim
          flash-nvim
          friendly-snippets
          gitsigns-nvim
          indent-blankline-nvim
          lualine-nvim
          markview-nvim
          neo-tree-nvim
          neoconf-nvim
          neodev-nvim
          noice-nvim
          nui-nvim
          nvim-cmp
          nvim-lint
          nvim-lspconfig
          nvim-notify
          nvim-spectre
          nvim-treesitter
          nvim-treesitter-context
          nvim-treesitter-textobjects
          nvim-ts-autotag
          nvim-ts-context-commentstring
          nvim-web-devicons
          persistence-nvim
          plenary-nvim
          telescope-fzf-native-nvim
          telescope-nvim
          todo-comments-nvim
          tokyonight-nvim
          trouble-nvim
          vim-illuminate
          vim-startuptime
          which-key-nvim
 
          snacks-nvim
          # LSP Helm
          vim-helm
          blink-cmp

          # Python
          #neotest            # BUILD ERRORS
          #neotest-python
          nvim-nio
          nvim-dap-python
          nvim-dap

          nvim-tree-lua
          #(vimPluginFromGitHub "e15ea121074e774e436eb2223929fde7a01d4f52" "main" "GeorgesAlkhouri/nvim-aider")

          { name = "LuaSnip"; path = luasnip; }
          { name = "mini.ai"; path = mini-nvim; }
          { name = "mini.bufremove"; path = mini-nvim; }
          { name = "catppuccin"; path = catppuccin-nvim; }
          { name = "mini.comment"; path = mini-nvim; }
          { name = "mini.indentscope"; path = mini-nvim; }
          { name = "mini.pairs"; path = mini-nvim; }
          { name = "mini.surround"; path = mini-nvim; }
        ];
        mkEntryFromDrv = drv:
          if lib.isDerivation drv then
            { name = "${lib.getName drv}"; path = drv; }
          else
            drv;
        lazyPath = pkgs.linkFarm "lazy-plugins" (builtins.map mkEntryFromDrv plugins);
      in
      ''
        require("lazy").setup({
          defaults = {
            lazy = true,
          },
          dev = {
            -- reuse files from pkgs.vimPlugins.*
            path = "${lazyPath}",
            patterns = { "." },
            -- fallback to download
            fallback = true,
          },
          spec = {
            { "LazyVim/LazyVim", import = "lazyvim.plugins" },
            -- The following configs are needed for fixing lazyvim on nix
            -- force enable telescope-fzf-native.nvim
            { "nvim-telescope/telescope-fzf-native.nvim", enabled = true },
            -- disable mason.nvim, use programs.neovim.extraPackages
            { "williamboman/mason-lspconfig.nvim", enabled = false },
            { "williamboman/mason.nvim", enabled = false },
            -- import/override with your plugins
            -- { import = "plugins" },
            -- treesitter handled by xdg.configFile."nvim/parser", put this line at the end of spec to clear ensure_installed
            {
                "nvim-treesitter/nvim-treesitter",
                opts = function(_, opts)
                  opts.ensure_installed = {}
                end,
            },
            { import = "plugins" }
          },
        })
      '';
  };

  # https://github.com/nvim-treesitter/nvim-treesitter#i-get-query-error-invalid-node-type-at-position
  xdg.configFile."nvim/parser".source =
    let
      parsers = pkgs.symlinkJoin {
        name = "treesitter-parsers";
        paths = (pkgs.vimPlugins.nvim-treesitter.withPlugins (plugins: with plugins; [
          c
          lua
          python
          javascript
        ])).dependencies;
      };
    in
    "${parsers}/parser";

  # Normal LazyVim config here, see https://github.com/LazyVim/starter/tree/main/lua
  #xdg.configFile."nvim/lua".source = ./lua;

}
