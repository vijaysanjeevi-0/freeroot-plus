#!/bin/bash
# freeroot-plus toolchain — runs inside the proot rootfs as fake root (-0).
# Optional pieces are non-fatal so the chain keeps going.
export HOME=/root

apt update && \
PKGS=(
  man-db manpages manpages-posix manpages-dev info less tldr
  build-essential gcc-multilib clang clang-format cmake pkg-config nasm gdb valgrind ltrace strace binutils xxd hexedit file bsdextrautils patchelf
  sudo curl wget aria2 rclone httpie mitmproxy nginx-light git git-lfs gh vim neovim nano tmux screen htop btop tree jq yq pandoc direnv
  sqlite3 postgresql-client default-mysql-client redis-tools
  ripgrep fzf fd-find bat eza zoxide ncdu lsof rsync pv bc gawk shellcheck parallel colordiff icdiff
  iproute2 net-tools iputils-ping dnsutils traceroute mtr-tiny nmap whois iptables ipset ufw ethtool proxychains4
  openssh-client sshpass netcat-openbsd socat openssl tcpdump iperf3 tshark termshark
  john hydra sqlmap gobuster binwalk steghide libimage-exiftool-perl lynis auditd
  unzip zip tar p7zip-full gzip bzip2 xz-utils zstd
  parted fdisk gdisk lvm2 e2fsprogs dosfstools
  python3 python3-pip python3-venv pipx python3-pwntools python3-requests
  golang-go rustc cargo ruby perl nodejs npm lua5.4 default-jdk-headless maven php-cli
  cron at procps psmisc util-linux pciutils usbutils sysstat
  docker.io docker-compose-v2 podman skopeo lxc lxc-templates lxc-utils uidmap bridge-utils
  qemu-system-x86 qemu-utils cpu-checker ovmf cloud-image-utils
) && \
VALID_PKGS=($(apt-cache --generate pkgnames | grep -Fx -f <(printf "%s\n" "${PKGS[@]}"))) && \
DEBIAN_FRONTEND=noninteractive apt install -y --no-install-recommends "${VALID_PKGS[@]}" && \
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/tldr" || exit 1

# optional niceties — never fatal
command -v batcat >/dev/null && ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"
command -v fdfind >/dev/null && ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"

# system-wide shell setup — applies to root, tmp, and any user created later
grep -q "freeroot-plus" /etc/bash.bashrc || cat >> /etc/bash.bashrc << 'EOF'
# freeroot-plus
export PATH="$HOME/.local/bin:$PATH"
command -v eza >/dev/null && alias ls='eza --icons=auto' && alias ll='eza -la --git'
alias rm='rm -i'
alias mv='mv -i'
alias cp='cp -i'
alias c='clear'
alias x='exit'
command -v batcat >/dev/null && alias cat='batcat'
alias qemu-tcg='qemu-system-x86_64 -accel tcg -cpu max -nographic'
alias update='sudo apt update --fix-missing && sudo apt full-upgrade -y && sudo apt autoremove -y && sudo apt autoclean'
login() { echo "[login] user: tmp  pass: 11111111"; su - tmp; }
command -v zoxide >/dev/null && eval "$(zoxide init bash)"
command -v direnv >/dev/null && eval "$(direnv hook bash)"
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash
EOF

# login shells (su -, ssh) chain /etc/profile -> /etc/profile.d -> /etc/bash.bashrc
echo '[ -f /etc/bash.bashrc ] && . /etc/bash.bashrc' > /etc/profile.d/freeroot-plus.sh

tldr --update || true
DEBIAN_FRONTEND=noninteractive apt full-upgrade -y && apt autoremove -y && apt autoclean

# regular user with full sudo — password: 11111111
if ! id tmp >/dev/null 2>&1; then
  useradd -m -s /bin/bash tmp
  echo 'tmp:11111111' | chpasswd
  echo 'tmp ALL=(ALL:ALL) NOPASSWD:ALL' > /etc/sudoers.d/tmp
  chmod 440 /etc/sudoers.d/tmp
fi

echo "User 'tmp' ready — password: 11111111 (sudo: NOPASSWD)"
