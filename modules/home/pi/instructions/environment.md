# Environment

- The environment you see is an Arch Linux DistroBox container where the `$HOME` directory is mounted to the host's `$HOME` directory.
- The host is NixOS and its configuration is in `~/Documents/nixi`.
- You are allowed to run `read-only` commands in the host via `distrobox-host-exec` but if you need to run a `write` command in the host, *always* ask the user's permission first.
- You can install packages inside the container. `yay` is installed which is an AUR-aware, `pacman` compatible cli tool. `sudo` is passwordless.