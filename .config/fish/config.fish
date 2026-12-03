# ==================================================
# Mochii // dotfles // fish
# Cross-distro shell configuration
# ==================================================

set -g fish_greeting ""

# ==================================================
# TOKYO NIGHT COLORS
# ==================================================

set -g fish_color_normal c0caf5
set -g fish_color_command 7aa2f7
set -g fish_color_keyword bb9af7
set -g fish_color_quote 9ece6a
set -g fish_color_redirection 7dcfff
set -g fish_color_end bb9af7
set -g fish_color_error f7768e
set -g fish_color_param c0caf5
set -g fish_color_comment 565f89
set -g fish_color_selection --background=292e42
set -g fish_color_search_match --background=3d59a1
set -g fish_color_operator 89ddff
set -g fish_color_escape bb9af7
set -g fish_color_autosuggestion 565f89
set -g fish_color_cwd 7aa2f7

# ==================================================
# PRIVILEGE HELPER (doas or sudo)
# ==================================================

function __priv --description "Run a command with doas or sudo"
    if type -q doas
        doas $argv
    else if type -q sudo
        sudo $argv
    else
        echo "dotfles: neither doas nor sudo is installed." >&2
        return 1
    end
end

# ==================================================
# PACKAGE MANAGER HELPERS
# ==================================================

function update --description "Update the system with the detected package manager"
    if type -q pacman
        __priv pacman -Syu
    else if type -q rpm-ostree
        __priv rpm-ostree upgrade
    else if type -q dnf
        __priv dnf upgrade --refresh -y
    else if type -q apt-get
        __priv apt-get update; and __priv apt-get upgrade -y
    else if type -q apk
        __priv apk update; and __priv apk upgrade
    else if type -q emerge
        __priv emerge --sync; and __priv emerge --update --deep --newuse @world
    else if type -q moss
        __priv moss sync -u
    else
        echo "dotfles: no supported package manager found." >&2
        return 1
    end
end

# Named pkg-install (not "install") so coreutils `install` keeps working.
function pkg-install --description "Install packages with the detected package manager"
    if test (count $argv) -eq 0
        echo "usage: pkg-install <package>..." >&2
        return 1
    end

    if type -q pacman
        __priv pacman -S --needed $argv
    else if type -q rpm-ostree
        __priv rpm-ostree install $argv
    else if type -q dnf
        __priv dnf install -y $argv
    else if type -q apt-get
        __priv apt-get install -y $argv
    else if type -q apk
        __priv apk add $argv
    else if type -q emerge
        __priv emerge --ask=n $argv
    else if type -q moss
        __priv moss package add $argv; or __priv moss install $argv
    else
        echo "dotfles: no supported package manager found." >&2
        return 1
    end
end

function remove --description "Remove packages with the detected package manager"
    if test (count $argv) -eq 0
        echo "usage: remove <package>..." >&2
        return 1
    end

    if type -q pacman
        __priv pacman -Rns $argv
    else if type -q rpm-ostree
        __priv rpm-ostree uninstall $argv
    else if type -q dnf
        __priv dnf remove -y $argv
    else if type -q apt-get
        __priv apt-get remove -y $argv; and __priv apt-get autoremove -y
    else if type -q apk
        __priv apk del $argv
    else if type -q emerge
        __priv emerge --unmerge --ask=n $argv
    else if type -q moss
        __priv moss package remove $argv; or __priv moss remove $argv
    else
        echo "dotfles: no supported package manager found." >&2
        return 1
    end
end

function search --description "Search packages with the detected package manager"
    if test (count $argv) -eq 0
        echo "usage: search <term>" >&2
        return 1
    end

    if type -q pacman
        pacman -Ss $argv
    else if type -q rpm-ostree
        if type -q dnf
            dnf search $argv
        else
            rpm-ostree search $argv
        end
    else if type -q dnf
        dnf search $argv
    else if type -q apt-get
        apt-cache search $argv
    else if type -q apk
        apk search $argv
    else if type -q emerge
        emerge --search $argv
    else if type -q moss
        moss search $argv
    else
        echo "dotfles: no supported package manager found." >&2
        return 1
    end
end

function clean --description "Clean the package manager cache"
    if type -q pacman
        __priv pacman -Sc
    else if type -q rpm-ostree
        __priv rpm-ostree cleanup -p
    else if type -q dnf
        __priv dnf clean all
    else if type -q apt-get
        __priv apt-get autoremove -y; and __priv apt-get clean
    else if type -q apk
        __priv apk cache clean
    else if type -q emerge
        __priv emerge --depclean
    else if type -q moss
        echo "dotfles: moss manages old states automatically; use 'moss state list'." >&2
    else
        echo "dotfles: no supported package manager found." >&2
        return 1
    end
end

# ==================================================
# FILE LISTING
# ==================================================

# Plain `ls`/`ll` show a tree; as soon as you pass flags (ls -lh) the real ls runs.
function ls --description "List the current directory"
    if set -q argv[1]; and string match -q -- '-*' $argv
        command ls $argv
    else if type -q tree
        tree -a -C -L 1 $argv
    else
        command ls -a $argv
    end
end

function ll --description "List the current directory, two levels deep"
    if set -q argv[1]; and string match -q -- '-*' $argv
        command ls -l $argv
    else if type -q tree
        tree -a -C -L 2 $argv
    else
        command ls -al $argv
    end
end

# ==================================================
# ALIASES
# ==================================================

alias ..='cd ..'
alias ...='cd ../..'

alias ports='ss -tuln'
alias sysinfo='fastfetch'

alias c='clear'
alias cls='clear'
alias reload='source ~/.config/fish/config.fish'
alias config='nvim ~/.config/fish/config.fish'

# ==================================================
# PROMPT // LEFT
# ==================================================

function fish_prompt
    set_color bb9af7
    printf '[%s]' (prompt_hostname)

    set_color 7dcfff
    printf '%s' "$USER"

    set_color --bold bb9af7
    printf ' 󰜴 '

    set_color normal
end

# ==================================================
# PROMPT // RIGHT
# ==================================================

function fish_right_prompt
    set_color c0caf5
    printf '%s' (prompt_pwd)

    set_color normal
end

# ==================================================
# ZOXIDE
# ==================================================

if type -q zoxide
    zoxide init fish | source
end

# ==================================================
# BLOCK CURSOR
# ==================================================

function fish_user_key_bindings
    fish_default_key_bindings

    set -g fish_cursor_default block
    set -g fish_cursor_insert block
    set -g fish_cursor_replace_one block
    set -g fish_cursor_visual block
end

# ==================================================
# ENVIRONMENT
# ==================================================

set -gx EDITOR nvim
set -gx VISUAL nvim

fish_add_path $HOME/.local/bin

# ==================================================
# HYPRLAND AUTO START (tty1 only)
# ==================================================

if status is-interactive
    and test (tty) = /dev/tty1
    and not set -q WAYLAND_DISPLAY

    if type -q start-hyprland
        exec start-hyprland
    else if type -q Hyprland
        if type -q dbus-run-session
            exec dbus-run-session Hyprland
        else
            exec Hyprland
        end
    end
end
