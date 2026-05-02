{ ... }:
{
  flake.homeManagerModules.tmux =
    { pkgs, ... }:
    let
      tmux-menu = pkgs.writeShellScriptBin "tmux-menu" ''
        {
          tmux list-sessions -F '#S' | grep -v '^_popup_' | while read -r session; do
            echo "SESSION:$session"
            tmux list-windows -t "$session" -F 'WINDOW:#S:#I #W'
          done
        } | sed 's/^SESSION:/▼ /' | sed 's/^WINDOW:/  ⦿ /' |
          fzf --reverse |
          awk '{
            if ($1 == "▼") {
              print $2
            } else if ($1 == "⦿") {
              print $2
            }
          }' |
          xargs tmux switch-client -t
      '';

      tmux-scratch = pkgs.writeShellScriptBin "tmux-scratch" ''
        session="_popup_scratchpad"

        if ! tmux has -t "$session" 2>/dev/null; then
          session_id="$(tmux new-session -dP -s "$session" -F '#{session_id}')"
          tmux set-option -s -t "$session_id" key-table popup
          tmux set-option -s -t "$session_id" status off
          tmux set-option -s -t "$session_id" prefix None
          session="$session_id"
        fi

        exec tmux attach -t "$session" >/dev/null
      '';
    in
    {
      home.packages = [ tmux-menu tmux-scratch ];

      home.file.".local/share/tmux/plugins/tpm".source = pkgs.fetchFromGitHub {
        owner = "tmux-plugins";
        repo  = "tpm";
        rev   = "v3.1.0";
        hash  = "sha256-CeI9Wq6tHqV68woE11lIY4cLoNY8XWyXyMHTDmFKJKI=";
      };

      programs.tmux = {
        enable        = true;
        baseIndex     = 1;
        escapeTime    = 0;
        mouse         = true;
        keyMode       = "vi";
        terminal      = "screen-256color";
        sensibleOnTop = false;

        plugins = with pkgs.tmuxPlugins; [
          {
            plugin = yank;
            extraConfig = ''
              bind-key -T copy-mode-vi v   send-keys -X begin-selection
              bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
              bind-key -T copy-mode-vi y   send-keys -X copy-selection-and-cancel
            '';
          }
          {
            plugin = resurrect;
            extraConfig = ''
              set -g @resurrect-strategy-vim  'session'
              set -g @resurrect-strategy-nvim 'session'
              set -g @resurrect-capture-pane-contents 'on'
              set -g @resurrect-processes 'ssh'
            '';
          }
          {
            plugin = continuum;
            extraConfig = ''
              set -g @continuum-save-interval '5'
              # set -g @continuum-restore 'on'
            '';
          }
          vim-tmux-navigator
        ];

        extraConfig = /* tmux */ ''
          # Prefix
          unbind C-b
          set  -g prefix C-Space
          bind    C-Space send-prefix

          # Pane indexing
          set -g pane-base-index 1
          set-window-option -g pane-base-index 1
          set-option -g renumber-windows on

          # Navigation
          bind -n M-H previous-window
          bind -n M-L next-window
          bind -n C-h select-pane -L
          bind -n C-j select-pane -D
          bind -n C-k select-pane -U
          bind -n C-l select-pane -R

          # Resizing
          bind -r h resize-pane -L 5
          bind -r j resize-pane -D 5
          bind -r k resize-pane -U 5
          bind -r l resize-pane -R 5
          bind -r m resize-pane -Z

          # Splits
          unbind '"'
          unbind %
          bind -  split-window -v -c "#{pane_current_path}"
          bind \\ split-window -h -c "#{pane_current_path}"
          bind c  new-window      -c "#{pane_current_path}"

          # Kill / rename
          bind-key X kill-pane
          bind-key r command-prompt -p "Rename session:" "rename-session '%%'"
          bind-key R rename-session "#{b:pane_current_path}"

          # Session picker and scratchpad
          bind w display-popup -E -w 30% -h 50% tmux-menu
          bind T display-popup -E -w 80% -h 80% tmux-scratch
          bind -T popup t   send-keys t
          bind -T popup q   send-keys q
          bind -T popup T   detach
          bind -T popup C-[ copy-mode

          # True colour passthrough
          set-option -sa terminal-overrides ",xterm*:Tc"

          # Status bar at the top
          set-option -g status-position top

          # Theme
          set -g status on
          set -g status-interval 5
          set -g status-style bg=default,fg=default
          set -g status-left-length  50
          set -g status-right-length 100

          set -g @pill_bg "colour2"
          set -g @pill_fg "default"
          set -g @pill_left_sep ""
          set -g @pill_right_sep ""

          set -g status-left " "
          set -g window-status-format         " #W "
          set -g window-status-current-format "#[fg=#{@pill_bg}]#{@pill_left_sep}#[bg=#{@pill_bg},fg=#{@pill_fg}] #W #[fg=#{@pill_bg},bg=default]#{@pill_right_sep}"
          set -g status-right                 "#[fg=#{@pill_bg}]#{@pill_left_sep}#[bg=#{@pill_bg},fg=#{@pill_fg}] #S #[fg=#{@pill_bg},bg=default]#{@pill_right_sep} "

          set-environment -g TMUX_PLUGIN_MANAGER_PATH "$HOME/.local/share/tmux/plugins"
          set -g @plugin 'thesast/tmux-transient-status'
          set -g @transient-status-delay '0.2'
          set -g @transient-status-stall '2.0'
          run '$HOME/.local/share/tmux/plugins/tpm/tpm'
        '';
      };
    };
}
