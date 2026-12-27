# Foxytoux Installer (freeroot-plus)

> Fork of [foxytouxxx/freeroot](https://github.com/foxytouxxx/freeroot) — proot Ubuntu for Termux, with git, wget, clang and more installed out of the box.

## Overview

This shell script is designed to automate the installation of Foxytoux, a lightweight Ubuntu environment using Proot. On first launch it also installs a full toolchain (`tools.sh`): compilers (gcc, clang, rust, go), dev tools (git, gh, gdb, cmake), security tools (nmap, sqlmap, mitmproxy, netcat), editors/terminal (neovim, bat, fzf, eza, zoxide), languages (python3, nodejs, ruby, php), containers/vm (docker, podman, qemu), and more.

## Prerequisites

- Bash shell environment
- Internet connectivity
- Wget installed
- Supported CPU architecture: x86_64 (amd64) or aarch64 (arm64)

## Installation

1. Clone the repository:

    ```sh
    git clone https://github.com/vijaysanjeevi-0/freeroot-plus.git
    cd freeroot-plus
    ```

2. Run the installer script:

    ```sh
    ./root.sh
    ```
    or
    ```sh
    bash root.sh
    ```

## Supported Architectures

- x86_64 (amd64)
- aarch64 (arm64)

## License

This Foxytoux Installer script is released under the [MIT License](LICENSE).

## Credits

Foxytoux Installer is developed and maintained by RecodeStudios.Cloud.
This installer has been made possible thanks to [dxomg](https://github.com/dxomg) for his proot code

---

**Note:** This script is intended for educational and experimental purposes. Use it responsibly and at your own risk.
