# NixOS · Charcoal Blue

A personal declarative NixOS configuration featuring Umbriel (Wayland),
Noctalia, Luciole, Colloid-Dark, Kitty, Zsh, Oh My Zsh, Starship, Neovim,
and Docker. The desktop uses a dark charcoal palette with blue accents.

## Repository structure

```text
.
├── flake.nix
├── flake.lock
├── configuration.nix
├── home.nix
├── hardware-configuration.nix
├── home/
│   ├── desktop.nix
│   └── stephanie.nix
├── modules/
│   └── gpu.nix
├── config/
│   └── nvim/
│       └── init.lua
├── theme/
│   └── Charcoal-Blue.json
└── assets/
    └── wallpaper.jpg
```

- `configuration.nix`: system configuration, desktop environment, and services.
- `home.nix`: Douglas's preferences and applications.
- `home/desktop.nix`: theme and desktop defaults shared by every user.
- `home/stephanie.nix`: Stephanie's preferences and applications.
- `modules/gpu.nix`: GPU drivers selected by vendor.
- `flake.lock`: pinned dependency versions;
- `hardware-configuration.nix`: generated locally for each machine and ignored by Git.
- `assets/wallpaper.jpg`: optional default wallpaper;

## Installing on a new machine

This configuration targets x86_64, UEFI (systemd-boot signed by Lanzaboote),
and NixOS 26.11.
Verify compatibility with the target machine. Boot from the NixOS live
installation media, partition the intended disk, and mount the file
systems accordingly. Do not format disks automatically.

With the root file system mounted at `/mnt` and the EFI system partition
at `/mnt/boot`, run the following commands as root. The
`/mnt/etc/nixos` directory must be empty or not yet exist.

```bash
mkdir -p /mnt/etc
git clone https://github.com/DouglasMai4/nixos-charcoal-blue.git /mnt/etc/nixos
nixos-generate-config --root /mnt
```

If Git is unavailable on the live media, use `nix-shell -p git`
temporarily. The `nixos-generate-config` command generates the
machine-specific hardware configuration without overwriting the existing
main configuration unless `--force` is used. Review the generated file,
especially partition mounts, swap, and EFI partition options. To avoid
the systemd-boot permissions warning, use `fmask=0077` and `dmask=0077`
for the vfat EFI partition when applicable.

The live installer does not use the installed system's Nix settings, and it
ignores the flake's `nixConfig` unless it is accepted interactively. Enable
the Noctalia binary cache explicitly in the live root shell before installing:

```bash
export NIX_CONFIG="${NIX_CONFIG:-}
extra-substituters = https://noctalia.cachix.org
extra-trusted-public-keys = noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
nixos-install --flake 'path:/mnt/etc/nixos#nixos-btw'
nixos-enter --root /mnt -c 'passwd douglas'
nixos-enter --root /mnt -c 'passwd stephanie'
```

Set the user passwords during this step, rather than committing it to Git.
Reboot and remove the installation media.

The `path:` prefix is used because `hardware-configuration.nix` is
local and ignored by Git. A regular Git flake excludes untracked files;
the explicit path reference allows Nix to use the generated hardware
configuration without committing it. Never keep secrets inside this
directory, even in ignored files: the source may be copied to the Nix store.

## GPU drivers

`charcoal.gpu.vendors` lists the GPUs in the machine, and only their drivers
are installed. The default in `configuration.nix` is `[ "intel" ]`. On other
hardware, override it in the local `hardware-configuration.nix`, which is not
committed, before installing or rebuilding:

```nix
charcoal.gpu.vendors = [ "amd" ];
```

| Vendor | Effect |
| --- | --- |
| `intel` | Adds the VA-API driver for Broadwell (2014) and newer |
| `amd` | Nothing extra; Mesa already provides video acceleration |
| `nvidia` | Uses the NVIDIA driver with open kernel modules |

- Combine vendors for hybrid graphics, such as `[ "intel" "nvidia" ]`. PRIME
  offload also needs the machine's bus IDs in `hardware.nvidia.prime`.
- NVIDIA GPUs older than Turing (GTX 16xx and RTX 20xx) require
  `hardware.nvidia.open = false` and may need a legacy driver package.
- Identify the GPU with `nix-shell -p pciutils --run "lspci | grep -Ei 'vga|3d|display'"`.
- Running `nixos-generate-config` again overwrites local overrides.

## Updating an installation

The Bash and Zsh `rebuild` alias already uses the correct path:

```bash
rebuild
```

It is equivalent to:

```bash
sudo nixos-rebuild switch --flake 'path:/etc/nixos#nixos-btw'
```

To build without activating the new system configuration:

```bash
sudo nixos-rebuild build --flake 'path:/etc/nixos#nixos-btw'
```

## Secure Boot

Lanzaboote signs systemd-boot and the boot images with keys stored in
`/var/lib/sbctl`. Keys are generated automatically on the first boot when
they are missing; until then, images are installed unsigned. Keep Secure Boot
disabled in the firmware while installing.

To enable it on an installed system:

1. Rebuild once after the first boot, so every boot image is signed, then
   confirm with `sudo sbctl verify`. Files whose names start with `kernel-`
   are expected to be unsigned. The same activation stages the keys, with
   Microsoft's, on the ESP for automatic enrollment.
2. In the firmware settings, keep Secure Boot enforcement off and delete the
   PK, KEK and db entries to enter Setup Mode. Leave the forbidden signature
   database (dbx) untouched.
3. Boot again: systemd-boot enrolls the staged keys before Linux starts. This
   also works on firmware that hides Secure Boot variables from the running
   system in Setup Mode.
4. Enable Secure Boot enforcement in the firmware, boot, and confirm that
   `bootctl status` reports `Secure Boot: enabled (user)`.

Back up `/var/lib/sbctl` somewhere safe; it is required to sign future
generations. A firmware administrator password prevents others from simply
disabling Secure Boot.

## Installation performance

The Noctalia, Umbriel, Luciole and greeter inputs track their upstream
`cachix` branches, which only point to commits already pushed to
`noctalia.cachix.org`, and keep their own locked Nixpkgs revision. Never add
`inputs.nixpkgs.follows` to them: it changes the derivation hashes and forces
local compilation.

ZapFast comes from the stable Nixpkgs channel, so it is downloaded from
`cache.nixos.org` instead of being compiled from source with its own Rust
toolchain and Git dependencies.

For a faster first installation, set `enablePersonalApps` in `home.nix` and
`enableGaming` in `configuration.nix` to false, install, confirm the base
system works, then enable them and rebuild. This defers downloads rather than
removing them.

Preview what will be built and downloaded before activating changes:

```bash
sudo nix build --dry-run 'path:/etc/nixos#nixosConfigurations.nixos-btw.config.system.build.toplevel'
```

Lines listed under "will be built" are compiled locally; a large number of
them usually means an input lost its binary cache.

Identical files in the Nix store are deduplicated automatically. A weekly
garbage collection removes unused store paths and generations older than
30 days, so older rollback entries may disappear.

## Wallpaper and theme

The Charcoal Blue palette is available at `theme/Charcoal-Blue.json`.
Home Manager installs and selects it automatically.

The default wallpaper is obtained with the Git clone, provided that
`assets/wallpaper.jpg` has been committed. Home Manager references the
image in the Nix store and sets it as Noctalia's default wallpaper.
If the image is absent, Noctalia retains its default wallpaper.

Greeter synchronization is enabled. The initial login screen may retain
its previous appearance until the first synchronization takes place.

Preferences changed through Noctalia's graphical settings are saved
locally and may override declarative defaults. Changing the wallpaper
through the interface does not require a rebuild.

## Neovim

A minimal text editor with the Charcoal Blue palette, relative line
numbers, two-space indentation by default, persistent undo, and a
native statusline. No LSP, plugin manager, or extra downloads are
required. Zed remains the primary IDE.

The configuration is located at `config/nvim/init.lua` and is installed
by Home Manager.

| Shortcut (normal mode) | Action |
| --- | --- |
| Space + w | Save the current file |
| Space + q | Close the window without discarding unsaved changes |
| Space + e | Open the native file explorer |
| Space + y | Copy to the system clipboard (operator) |
| Space + p | Paste from the system clipboard |
| Esc | Clear search highlighting |

Standard Neovim commands such as `:wq`, `/search`, and `:find`
remain available. In visual mode, `<` and `>` adjust indentation and
preserve the selection.

## Security and compatibility

- This repository is a personal configuration, not an ISO image.
- The `nixos-btw` profile has two administrator accounts: `douglas` and
  `stephanie`. Only `douglas` belongs to the `docker` group.
- Docker group membership grants root-equivalent access; only trusted
  administrators should belong to it.
- Greeter passwordless appearance synchronization is limited to `douglas`.
- Steam and gaming support remain optional through `enableGaming`.
- To test only the desktop in a VM before installing personal applications,
  set `enablePersonalApps` to false.
- Preserve `system.stateVersion` and `home.stateVersion` for existing installations.
- Preserve `flake.lock` for reproducible rebuilds.
- This configuration is based on files tested in a VM. Validate the installation
  on the target machine.
