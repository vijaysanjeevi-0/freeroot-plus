#!/bin/sh

ROOTFS_DIR=$(pwd)
export PATH=$PATH:~/.local/usr/bin
max_retries=50
timeout=1
ARCH=$(uname -m)

if [ "$ARCH" = "x86_64" ]; then
  ARCH_ALT=amd64
elif [ "$ARCH" = "aarch64" ]; then
  ARCH_ALT=arm64
else
  printf "Unsupported CPU architecture: ${ARCH}"
  exit 1
fi

if [ ! -e $ROOTFS_DIR/.base_installed ]; then
  echo "#######################################################################################"
  echo "#"
  echo "#                                      Foxytoux INSTALLER"
  echo "#"
  echo "#                           Copyright (C) 2024, RecodeStudios.Cloud"
  echo "#"
  echo "#"
  echo "#######################################################################################"

  read -p "Do you want to install Ubuntu base? (YES/no): " install_ubuntu
fi

case $install_ubuntu in
  [yY][eE][sS])
    wget --tries=$max_retries --timeout=$timeout --no-hsts -O /tmp/rootfs.tar.gz \
      "http://cdimage.ubuntu.com/ubuntu-base/releases/20.04/release/ubuntu-base-20.04.4-base-${ARCH_ALT}.tar.gz"
    tar -xf /tmp/rootfs.tar.gz -C $ROOTFS_DIR
    touch $ROOTFS_DIR/.base_installed
    ;;
  *)
    echo "Skipping Ubuntu installation."
    ;;
esac

if [ ! -e $ROOTFS_DIR/.proot_installed ]; then
  mkdir $ROOTFS_DIR/usr/local/bin -p
  wget --tries=$max_retries --timeout=$timeout --no-hsts -O $ROOTFS_DIR/usr/local/bin/proot "https://raw.githubusercontent.com/foxytouxxx/freeroot/main/proot-${ARCH}"

  while [ ! -s "$ROOTFS_DIR/usr/local/bin/proot" ]; do
    rm $ROOTFS_DIR/usr/local/bin/proot -rf
    wget --tries=$max_retries --timeout=$timeout --no-hsts -O $ROOTFS_DIR/usr/local/bin/proot "https://raw.githubusercontent.com/foxytouxxx/freeroot/main/proot-${ARCH}"

    if [ -s "$ROOTFS_DIR/usr/local/bin/proot" ]; then
      chmod 755 $ROOTFS_DIR/usr/local/bin/proot
      break
    fi

    chmod 755 $ROOTFS_DIR/usr/local/bin/proot
    sleep 1
  done

  chmod 755 $ROOTFS_DIR/usr/local/bin/proot
  touch $ROOTFS_DIR/.proot_installed
fi

if [ ! -e $ROOTFS_DIR/.resolv_conf ]; then
  printf "nameserver 1.1.1.1\nnameserver 1.0.0.1" > ${ROOTFS_DIR}/etc/resolv.conf
  touch $ROOTFS_DIR/.resolv_conf
fi

CYAN='\e[0;36m'
WHITE='\e[0;37m'

RESET_COLOR='\e[0m'

display_gg() {
  echo -e "${WHITE}___________________________________________________${RESET_COLOR}"
  echo -e ""
  echo -e "           ${CYAN}-----> Mission Completed ! <----${RESET_COLOR}"
}

clear
display_gg

# Ask whether to also install the full toolchain
if [ ! -e $ROOTFS_DIR/.tools_run ]; then
  read -p "Install full toolchain now? (tools.sh) (YES/no): " run_tools
  case $run_tools in
    [yY][eE][sS])
      bash "$ROOTFS_DIR/tools.sh"
      touch $ROOTFS_DIR/.tools_run
      ;;
  esac
fi

# Ask whether to install docker or udocker
if [ ! -e $ROOTFS_DIR/.docker_asked ]; then
  read -p "Install Docker or udocker? (docker/udocker/no): " docker_choice
  case $docker_choice in
    [dD][oO][cC][kK][eE][rR])
      $ROOTFS_DIR/usr/local/bin/proot \
        --rootfs="${ROOTFS_DIR}" -b /dev -b /sys -b /proc -b /etc/resolv.conf \
        --kill-on-exit <<'EOF'
apt-get update && apt-get install -y docker.io docker-compose-v2
EOF
      touch $ROOTFS_DIR/.docker_installed
      ;;
    [uU][dD][oO][cC][kK][eE][rR])
      $ROOTFS_DIR/usr/local/bin/proot \
        --rootfs="${ROOTFS_DIR}" -b /dev -b /sys -b /proc -b /etc/resolv.conf \
        --kill-on-exit <<'EOF'
apt-get update && apt-get install -y udocker
udocker pull ubuntu
EOF
      touch $ROOTFS_DIR/.docker_installed
      ;;
    *)
      echo "Skipping docker/udocker installation."
      touch $ROOTFS_DIR/.docker_asked
      ;;
  esac
fi

$ROOTFS_DIR/usr/local/bin/proot \
  --rootfs="${ROOTFS_DIR}" \
  -0 -w "/root" -b /dev -b /sys -b /proc -b /etc/resolv.conf --kill-on-exit