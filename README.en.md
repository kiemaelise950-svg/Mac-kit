# Tahoe Kit

Install a complete **macOS Tahoe** desktop on **Ubuntu 26.04**, with a single
command, and return to stock Ubuntu just as easily.

> Unofficial project, not affiliated with Apple. Themes are GPL-3; Apple
> wallpapers are never redistributed.

## Install

```bash
curl -fsSL https://github.com/kiemaelise950-svg/Mac-kit/releases/latest/download/i \
  -o /tmp/tahoe && bash /tmp/tahoe
```

The bootstrap downloads a versioned package, **verifies its SHA-256**, extracts
it, and opens a numbered menu. No commands to memorise.

## What you get

| Component | Detail |
|---|---|
| GTK theme | MacTahoe (dark, accents, shell included) |
| Icons | MacTahoe |
| Cursor | MacTahoe-dark |
| Dock | Dash2Dock Animated: bottom, floating, auto-hide |
| Blur | Blur my Shell: Liquid Glass panel and menus |
| Minimise effect | Magic Lamp, integrated with the dock |
| Quick settings | Quick Settings Tweaks |
| Launcher | ULauncher + Liquid Glass theme (Super+Space) |
| Browser | Safari-like Firefox theme |
| Font | Inter installed, UI in Ubuntu Sans 11 (scale 1.22) |
| Login screen | Tahoe GDM |
| Wallpaper | locally generated Tahoe blue gradient (no Apple asset) |

## Menu

```
1) Install full Tahoe (recommended)
2) Install Tahoe without GDM
3) Verify / repair the installation
4) Return to stock Ubuntu
5) Quit
```

If an installation was interrupted, a **Resume installation** entry appears
automatically. `tahoe resume` does the same.

## Requirements

- Ubuntu **26.04** (LTS), GNOME Shell **50**, Wayland
- 10 GB free minimum (25 GB for a Timeshift snapshot)
- Network access for components not bundled in the payload
- `sudo` for packages and GDM

## Safety and reversibility

- `--dry-run`: print everything without changing anything, including state.
- Every phase is idempotent.
- Before changing settings, the kit backs up **only the keys and files it
  touches** in `~/.local/share/tahoe-kit/backup/`.
- The original GDM is backed up before any change.
- `tahoe uninstall` restores that exact profile (theme, wallpaper, shortcuts,
  Firefox, ULauncher), then disables the kit extensions.
- The mode (`normal`/`leger`) and options are persisted; `tahoe repair`
  respects them.
- Full log in `~/.local/state/tahoe-kit/`.

The `sudo` timestamp expires after 15 minutes; the kit refreshes it before each
privileged operation. On a slow machine, a second prompt may appear during the
theme build or before GDM.

## Options

```
--dry-run      Print without executing
--yes, -y      Defaults, no questions
--leger        Light mode (4 GB RAM)
--minimal      Compile a single theme variant
--no-gdm       Do not touch the login screen
--ignore-os    Force on an unsupported version
--debug        Trace mode
```

## Development

```bash
git clone https://github.com/kiemaelise950-svg/Mac-kit
cd tahoe-kit
./tests/shellcheck.sh
TAHOE_DEV_DIR="$PWD" ./i --help
./bin/tahoe --dry-run verify
```

Build and test the real release chain:

```bash
./scripts/fetch-payload.sh
./scripts/build-release.sh
./tests/smoke.sh
```

## Publishing

```bash
./scripts/set-repo.sh your-account/tahoe-kit
git tag v0.2.0
git push origin v0.2.0
```

The `release.yml` workflow builds the payload, runs the smoke test, publishes
`i`, `tahoe-kit.tar.gz` and its SHA-256, then tests the public release. It
refuses to publish while the `kiemaelise950-svg/Mac-kit` placeholder remains or if the
tag does not match `VERSION`.

## License

GPL-3.0 — see `LICENSE` and `NOTICE` for component credits.
