install_apt_get_packages() {
  local packages=(
    bat
    bc
    colorized-logs
    curl
    figlet
    grc
    htop
    jq
    keychain
    libatomic1
    nano
    ncdu
    python3-libtmux
    ripgrep
    tmux
    tree
    unzip
    vcsh
    wget
    xz-utils
  )

  if sudo --non-interactive true 2>/dev/null; then
    sudo apt-get update -qq && \
      sudo env DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends -qq "${packages[@]}"
  else
    if command -v apt-get-userspace >/dev/null; then
      apt-get-userspace "${packages[@]}"
    else
      local tmp_apt=$(mktemp)
      curl --fail --location --show-error --silent \
        --output $tmp_apt \
        https://raw.githubusercontent.com/sabrehagen/dotfiles-scripts/master/.local/bin/apt-get-userspace
      chmod +x $tmp_apt
      $tmp_apt "${packages[@]}"
      rm --force $tmp_apt
    fi
    source $HOME/.zshenv
  fi
}

install_dotfiles() {
  vcsh clone https://github.com/sabrehagen/dotfiles-vcsh

  vcsh clone https://github.com/sabrehagen/dotfiles-git &
  vcsh clone https://github.com/sabrehagen/dotfiles-grc &
  vcsh clone https://github.com/sabrehagen/dotfiles-htop &
  vcsh clone https://github.com/sabrehagen/dotfiles-nano &
  vcsh clone https://github.com/sabrehagen/dotfiles-scripts &
  vcsh clone https://github.com/sabrehagen/dotfiles-ssh &
  vcsh clone https://github.com/sabrehagen/dotfiles-tmux &

  wait
}

install_github_releases() {
  local dra_version=$(curl --fail --head --location --output /dev/null --silent --write-out '%{url_effective}' https://github.com/devmatteini/dra/releases/latest | xargs basename)
  curl --fail --location --show-error --silent \
    --output $HOME/dra.deb \
    https://github.com/devmatteini/dra/releases/download/$dra_version/dra_${dra_version}-1_amd64.deb && \
    mkdir --parents $HOME/.apt && \
    dpkg-deb --extract $HOME/dra.deb $HOME/.apt && \
    rm $HOME/dra.deb

  source $HOME/.zshenv

  # Ensure dra install path exists
  mkdir --parents $HOME/.local/bin

  curl --fail --location --show-error --silent \
    --output $HOME/fastfetch.deb \
    https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-amd64.deb && \
    dpkg-deb --extract $HOME/fastfetch.deb $HOME/.apt && \
    rm $HOME/fastfetch.deb &
  dra eza-community/eza &
  dra junegunn/fzf &
  dra sharkdp/fd &
  dra xxxserxxx/gotop &
  (dra gsamokovarov/jump && [ -f $HOME/.local/bin/jump ] || mv $HOME/.local/bin/jump* $HOME/.local/bin/jump) &

  wait
}

install_npm_packages() {
  local node_version=$(curl --fail --location --show-error --silent https://nodejs.org/dist/index.json | jq --raw-output 'first(.[] | select(.lts != false) | .version)')
  mkdir --parents $HOME/.apt/usr
  curl --fail --location --show-error --silent https://nodejs.org/dist/$node_version/node-$node_version-linux-x64.tar.xz | \
    tar --directory $HOME/.apt/usr --extract --strip-components 1 --xz

  source $HOME/.zshenv

  npm install --global \
    clipboard-cli \
    diff-so-fancy \
    http-server \
    nodemon \
    rebase-editor
}

install_python_packages() {
  curl --fail --location --show-error --silent https://astral.sh/uv/install.sh | command sh

  uv tool install posting &
  uv tool install shell-gpt &
  uv tool install tldr &

  wait
}

install_tmux_packages() {
  git clone --depth 1 https://github.com/tmux-plugins/tpm $HOME/.tmux/plugins/tpm
  $HOME/.tmux/plugins/tpm/bin/install_plugins
}

install_dependencies() {
  install_apt_get_packages
  install_github_releases
  install_npm_packages
  install_python_packages
}

# If expected system dependency is not found, install system dependencies
if ! command -v batcat >/dev/null; then
  install_dependencies
fi

# If expected dotfiles repository is not found, install dotfiles
if [ ! -d $HOME/.config/vcsh/repo.d/dotfiles-tmux.git ]; then
  install_dotfiles
fi

# If expected tmux package is not found, install tmux packages
if [ ! -d $HOME/.tmux/plugins/tpm ]; then
  install_tmux_packages
fi
