# Tahoe Kit — the macOS Tahoe desktop on Ubuntu 26.04

[![Latest release](https://img.shields.io/github/v/release/kiemaelise950-svg/tahoe-kit?label=release&color=1668e3)](https://github.com/kiemaelise950-svg/tahoe-kit/releases/latest)
[![GPL-3.0 license](https://img.shields.io/badge/license-GPL--3.0-1668e3.svg)](LICENSE)
[![Ubuntu 26.04 LTS](https://img.shields.io/badge/Ubuntu-26.04%20LTS-E95420.svg)](https://ubuntu.com/)
[![GNOME 50 · Wayland](https://img.shields.io/badge/GNOME-50%20%C2%B7%20Wayland-4a86cf.svg)](https://www.gnome.org/)

**Tahoe Kit** turns **Ubuntu 26.04 LTS** (GNOME 50, Wayland) into a **macOS Tahoe** desktop: MacTahoe theme, icons, floating dock, Liquid Glass blur and GDM login screen, installed in one line and cleanly reversible to Ubuntu.

**[Landing page (English)](https://kiemaelise950-svg.github.io/tahoe-kit/en/) · [Site officiel (français)](https://kiemaelise950-svg.github.io/tahoe-kit/) · [README français](README.md)**

![Tahoe desktop on Ubuntu 26.04](docs/assets/tahoe-desktop.webp)
*Desktop and Control Center — auto-hiding Dash2Dock, shell blur, MacTahoe icons and Liquid Glass quick settings on Ubuntu 26.04 (Wayland).*

![GNOME Settings in Tahoe style](docs/assets/tahoe-settings.webp)
*GTK windows and settings — dark sidebar, left-aligned window buttons and MacTahoe controls.*

[![Tahoe Kit video demo (59 seconds)](docs/assets/demo-poster.webp)](docs/assets/demo.mp4)
*59-second demo — [watch the MP4](docs/assets/demo.mp4), recorded on Ubuntu 26.04 with Tahoe Kit 0.2.2: floating dock, Liquid Glass Control Center and system settings.*

Install a complete **macOS Tahoe** desktop on **Ubuntu 26.04** with one command,
and return to stock Ubuntu just as easily. Preview, [video demo](https://kiemaelise950-svg.github.io/tahoe-kit/en/#demo) and [FAQ](https://kiemaelise950-svg.github.io/tahoe-kit/en/#faq) are on the [project site](https://kiemaelise950-svg.github.io/tahoe-kit/en/).

> Unofficial project, not affiliated with Apple. Themes are GPL-3; Apple
> wallpapers are never redistributed.

## Why Tahoe Kit?

- **macOS Tahoe theme for Ubuntu 26.04**: matching MacTahoe GTK 3/4, GNOME Shell, icons, cursor and GDM.
- **Measured Liquid Glass**: blur reserved for the panel, menus and dock; content surfaces stay readable.
- **Verified one-liner**: release archive checked against SHA-256, no manual theme build.
- **Clean rollback**: only the keys and files that are changed get backed up, then `tahoe uninstall` restores the original state.
- **Under 6 GB of RAM**: light mode turns on automatically (application blur off, single theme variant).
- **Wayland first**: built for GNOME 50 on Ubuntu 26.04 LTS.

## Install

```bash
curl -fsSL https://github.com/kiemaelise950-svg/tahoe-kit/releases/latest/download/i \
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
| Wallpaper | Tahoe photo shipped with the kit (no Apple asset) |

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

After an action (install, verify, repair, uninstall) the kit returns to the
menu. Only **Quit** closes it; `tahoe install`, `tahoe verify`, etc. still return
an exit code for scripts.

## Requirements

- Ubuntu **26.04** (LTS), GNOME Shell **50**, Wayland
- ≈ **3 GB** free in minimal mode, ≈ **5 GB** in full mode (estimate)
- Network access for components not bundled in the payload
- `sudo` for packages, Timeshift and GDM

The kit measures free space on `/`, `$HOME` and `/tmp`, shows
“required ≈ X GB · available Y GB” and asks for confirmation when space looks
tight. Nothing is blocked outright.

If **Timeshift** is installed and configured, the kit offers a snapshot before
installing. If it is missing, it offers to install it; a failure returns to the
menu. Without Timeshift (or without a configured destination), the install
continues without a snapshot.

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
--leger        Light mode (limited RAM)
--minimal      Compile a single theme variant
--no-gdm       Do not touch the login screen
--ignore-os    Force on an unsupported version
--debug        Trace mode
```

## Development

```bash
git clone https://github.com/kiemaelise950-svg/tahoe-kit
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
git tag v0.2.2
git push origin v0.2.2
```

The `release.yml` workflow builds the payload, runs the smoke test, publishes
`i`, `tahoe-kit.tar.gz` and its SHA-256, then tests the public release. It
refuses to publish while the `TON-USER/tahoe-kit` placeholder remains or if the
tag does not match `VERSION`.

GitHub Pages serves the `docs/` folder: French landing page (`/`), English
landing page (`/en/`), `robots.txt`, `sitemap-tahoe-kit.xml` (alias
`sitemap.xml`) and `llms.txt`. After a
deployment, submit the pages to IndexNow (Bing, Yandex, Seznam, Naver):

```bash
./scripts/indexnow.sh
```

## Links

- [GitHub repository](https://github.com/kiemaelise950-svg/tahoe-kit)
- [Releases and download](https://github.com/kiemaelise950-svg/tahoe-kit/releases)
- [English landing page](https://kiemaelise950-svg.github.io/tahoe-kit/en/)
- [Page française](https://kiemaelise950-svg.github.io/tahoe-kit/)
- [Discussions](https://github.com/kiemaelise950-svg/tahoe-kit/discussions)

## License

GPL-3.0 — see `LICENSE` and `NOTICE` for component credits.
