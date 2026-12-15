# Export desktop environment shell configuration
eval "$($DESKTOP_ENVIRONMENT_SOURCE_DESKTOP_ENVIRONMENT/docker/scripts/environment.sh 2>/dev/null)"

# Match host pam_umask 002 in non-PAM shells like docker exec
umask 002

# Set environment x display
export DISPLAY=$DESKTOP_ENVIRONMENT_X_DISPLAY

# Set hostname
export HOSTNAME=${DESKTOP_ENVIRONMENT_HOSTNAME:-$(hostname)}

# Export xdg user config directory
export XDG_CONFIG_DIR=$HOME/.config

# Export xdg user runtime directory
mkdir -p -m u=rwx,go= $HOME/.local/run
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-$HOME/.local/run}

# Export xdg user session type
export XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-x11}

# Set aws config path
export AWS_CONFIG_FILE=$HOME/.config/aws/config

# Make tree always output colour
export CLICOLOR_FORCE=1

# Set dbus session bus address
export DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-unix:path=$HOME/.local/run/dbus-session-bus}

# Force colour output when no tty attached
export FORCE_COLOR=1

# Set fzf path
export FZF_BASE=$HOME/.fzf/bin/fzf

# Additional fzf bindings
export FZF_CTRL_R_OPTS='--bind=ctrl-j:accept'

# Set go path
export GOPATH=$HOME/go

# Set locale
export LC_ALL=en_US.UTF-8

# Add user binaries to path
export PATH=$HOME/.local/bin:$PATH

# Add bun binaries to path
export BUN_INSTALL=$HOME/.bun
export PATH=$BUN_INSTALL/bin:$PATH

# Add go binaries to path
export PATH=$HOME/go/bin:$PATH

# Add rust binaries to path
export PATH=$HOME/.cargo/bin:$PATH

# Add yarn binaries to path
export PATH=$HOME/.yarn/bin:$PATH

# Use qt5ct for qt application theming
export QT_QPA_PLATFORMTHEME=qt5ct

# Export qt5ct library path
export LD_LIBRARY_PATH=/opt/qt5ct/src/qt5ct-common:$LD_LIBRARY_PATH

# Export zig version manager configuration
export ZVM_INSTALL=$HOME/.zvm/self
export PATH=$PATH:$HOME/.zvm/bin
export PATH=$PATH:$ZVM_INSTALL

# Host that runs server-only services
export SERVER_HOSTNAME=erika

# Set ssh socket path
export SSH_AUTH_SOCK=/tmp/ssh-agent.sock

# Pin termux pkg mirror
export TERMUX_PKG_NO_MIRROR_SELECT=1

# Set tmux plugin manager path
export TMUX_PLUGIN_MANAGER_PATH=$HOME/.tmux/plugins

# Set timezone
export TZ=Australia/Sydney

# Set current user
export USER=${USER:-$(whoami)}

# Add user apt binaries to path if available
test -d $HOME/.apt && export PATH=$HOME/.apt/bin:$HOME/.apt/sbin:$HOME/.apt/usr/bin:$HOME/.apt/usr/sbin:$PATH

# Add user apt libraries to path if available
test -d $HOME/.apt && export LD_LIBRARY_PATH=$HOME/.apt/usr/lib:$HOME/.apt/usr/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH

# Export private environment values
source $HOME/.zshenv-private 2>/dev/null
