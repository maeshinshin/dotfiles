# dotfiles

nix-darwin / NixOS + home-manager configuration. Each host is managed by a single YAML file.

## Layout

```
hosts/<hostName>.yaml                   host configuration (the only file you usually edit)
hosts/<hostName>.hardware.nix           NixOS only: hardware-configuration.nix
modules/{darwin,nixos,home}.nix         feed the YAML into each configuration
lib/                                    YAML loading
```

- The file name becomes the hostname (set by nix-darwin / NixOS)

## YAML

```yaml
platform: aarch64-darwin        # aarch64-darwin / x86_64-darwin / x86_64-linux / aarch64-linux

user:
  name: maeshin
  uid: 501                     # optional on NixOS
  shell: !pkg bashInteractive

brew:                          # macOS only
  brews: [git]
  casks: [firefox]

system:
  packages: [vim]              # environment.systemPackages
  settings: {}                 # nix-darwin / NixOS options, as is

home:
  packages: [ripgrep]          # home.packages
  settings: {}                 # home-manager options, as is
```

- `platform` must be a single top-level line (`platform: <value>`), since it is read before the YAML is parsed
- Package names are nixpkgs attribute names (dotted paths like `bat-extras.batman` work)
- To pass a package as a value, tag it with `!pkg <name>`

## Setup on a new Mac

### 1. Install Nix

Use the official installer (multi-user). See <https://nixos.org/download> for the current command.

```sh
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
```

Open a new terminal afterwards so that `nix` is on `PATH`.

> Don't use the Determinate Systems installer: it manages Nix itself, which conflicts with nix-darwin managing Nix (`nix.gc`, `nix.optimise`, `nix.settings`).

Flakes aren't enabled yet, so the commands until the first switch pass `--extra-experimental-features 'nix-command flakes'`.

### 2. Clone this repository

A fresh Mac has no `git` (`/usr/bin/git` only asks to install the Command Line Tools), so borrow one from nixpkgs:

```sh
mkdir -p ~/git
nix --extra-experimental-features 'nix-command flakes' run nixpkgs#git -- \
  clone https://github.com/maeshinshin/dotfiles.git ~/git/dotfiles
cd ~/git/dotfiles
```

### 3. Add the host

Pick a lowercase hostname and create `hosts/<hostName>.yaml` by copying an existing host and editing it. Check `platform`, `user.name` and `user.uid` (`id -u`).

Sign in to the App Store, so Xcode can be installed.

### 4. First switch (installs nix-darwin)

nix-darwin isn't installed yet, so run `darwin-rebuild` from its flake. The hostname doesn't match yet, so name the configuration explicitly:

```sh
sudo -H nix --extra-experimental-features 'nix-command flakes' \
  run nix-darwin/master#darwin-rebuild -- switch --flake .#<hostName>
```

If it stops on any of these, fix it and run the same command again:

- `Unexpected files in /etc`: move the listed files aside, e.g. `sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin`
- `You have not agreed to the Xcode license`: just run it again (the license is accepted before Homebrew runs)
- `Unable to remove some files ... Full Disk Access`: allow your terminal in System Settings → Privacy & Security → Full Disk Access, then restart the terminal

Open a new terminal afterwards, and check the hostname:

```sh
hostname                     # should print <hostName>
scutil --get LocalHostName   # what darwin-rebuild uses
```

### 5. From now on

```sh
nh darwin switch             # apply (NH_FLAKE points at this repository)
nh darwin build              # build only
```

Or without nh:

```sh
sudo -H darwin-rebuild switch --flake ~/git/dotfiles
```

Run these in a real terminal: `sudo` needs one to ask for the password or Touch ID.

## Setup on NixOS

1. Install NixOS, and clone this repository
2. Create `hosts/<hostName>.yaml` with `platform: x86_64-linux` (or `aarch64-linux`), and copy `/etc/nixos/hardware-configuration.nix` next to it as `<hostName>.hardware.nix`
3. First switch: `sudo nixos-rebuild switch --flake .#<hostName>`
4. From now on: `nh os switch`, or `sudo nixos-rebuild switch --flake .`

## Maintenance

```sh
nix flake update             # update inputs (nixpkgs, Homebrew taps, nix-index database, ...)
nh darwin switch             # then apply
nix fmt                      # format the Nix files
```

## Notes

- YAML is parsed on the `platform` architecture, so hosts of other architectures can't be evaluated (`nix flake check` on a Mac fails if there are Linux hosts)
- Homebrew uses `cleanup = "zap"`, so anything not listed in the YAML is removed
- Sign in to the App Store before applying, so Xcode can be installed (`homebrew.masApps`). On the first install, applying may stop with "You have not agreed to the Xcode license": run the switch again, and the license is accepted before Homebrew runs
- Use lowercase hostnames: Nix matches configuration names case-sensitively, while macOS hostnames and file names are case-insensitive
