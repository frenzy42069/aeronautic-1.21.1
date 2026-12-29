# aeronautic 1.21.1

Minecraft 1.21.1 modpack (NeoForge 21.1.268) shipped as a **PrismLauncher instance that is also a git repository**. Clients update with `git pull` instead of re-downloading every file.

## Layout

| Path | Tracked? | Purpose |
|---|---|---|
| `instance.cfg`, `mmc-pack.json`, icon png | yes | Prism instance definition (Java settings sanitized) |
| `minecraft/mods/` | yes | 170 mods |
| `minecraft/config/`, `kubejs/`, `data/`, `tacz/`, `resourcepacks/` | yes | pack content |
| `minecraft/saves/`, `logs/`, `options.txt`, `servers.dat`, `xaero/`, … | no | per-client runtime state (`.gitignore`) |
| `scripts/` | yes | build + update tooling |
| `.github/workflows/release.yml` | yes | CI/CD |

## Client install

Large binaries (big resourcepacks, large mods) are stored in **Git LFS**. One-time setup:

```bash
git lfs install   # global, once per machine
```

Then clone straight into the Prism instances folder:

```bash
git clone <repo-url> ~/.local/share/PrismLauncher/instances/aeronautic-1.21.1
cd ~/.local/share/PrismLauncher/instances/aeronautic-1.21.1 && git lfs pull
```

Prism picks up `instance.cfg` from the folder automatically. Java is resolved per-client (`AutomaticJava=true`), no absolute paths baked in.

## Client update (git, no full re-download)

```bash
cd ~/.local/share/PrismLauncher/instances/aeronautic-1.21.1
bash scripts/update.sh
```

`update.sh` fetches, fast-forwards (or merges), stashes/restores local tracked-file edits, pulls LFS objects, and reports the result. Runtime files (saves, logs, options) are gitignored, so pulls never touch them — only changed binaries move over the wire.

Manual equivalent: `git pull --ff-only`.

## Windows clients

Install **Git for Windows** (includes git, bash and git-lfs), then once per machine:

```
git lfs install
```

Update with either:

- double-click `scripts\update.cmd`, or from cmd.exe: `scripts\update.cmd`
- or Git Bash: `bash scripts/update.sh`

`.gitattributes` pins `*.sh` to LF so Windows checkouts never mangle the scripts.

## Non-technical clients (no git knowledge)

Two double-clickable entry points at the instance root:

| File | What it does |
|---|---|
| `Install-Aeronautic.cmd` | installs git + Git LFS if missing (portable, no admin), clones the pack into Prism's instances folder, pulls LFS binaries |
| `Update-Aeronautic.cmd` | updates in place: fetch → pull → stash/restore local edits → LFS pull → re-apply config overrides |

Both open a console window, print plain-language progress, and wait for Enter at the end. Linux/macOS clients run `scripts/update.sh` (double-click opens a terminal on most desktops); it bootstraps git-lfs into `~/.local/bin` itself if missing.

## Server

Two ways:

1. **Release zip** — download `aeronautic-<tag>-server.zip` from the GitHub Release, unzip, run `./start-server.sh`. It installs NeoForge server files on first run (needs network once), then launches with ZGC.
2. **Git clone** — clone the repo, run `./scripts/build-release.sh` locally to produce the server zip, or copy `minecraft/{mods,config,kubejs,tacz,data}` into a server folder and use the same start script.

Server mods = client mods minus the client-only list in `scripts/server-exclude.txt`.

## Config overrides (defaults survive client edits)

- `minecraft/config/` — **tracked** pack defaults. Pulled on every update.
- `minecraft/config-local/` — **ignored** client overrides, same relative paths.
- `scripts/update.sh` re-applies `config-local/` over `config/` after every pull, so your tweaks survive updates; upstream default changes apply to files you haven't overridden.
- `minecraft/saves/`, `logs/`, `options.txt`, etc. are fully ignored — never pulled, never pushed.

Create an override and edit it:

```bash
scripts/config-edit.sh aeronautics-client.toml   # copies config/ → config-local/, opens editor
```

Reset one file to the pack default: `rm minecraft/config-local/aeronautics-client.toml`.

## Authoring a release (change defaults, remove resourcepacks)

Work in the repo (= the instance folder), commit, tag, push. CI builds + publishes automatically:

```bash
# change a default config
$EDITOR minecraft/config/aeronautics-server.toml

# remove resourcepacks (the 143MB one is LFS-tracked; git rm handles it)
git rm "minecraft/resourcepacks/Crystal Vanilla Tweaks 1.2 1.21x.zip"

git commit -am "tune defaults; drop Crystal Vanilla Tweaks"
git tag v1.3.0 && git push origin main --tags
```

Clients then run `bash scripts/update.sh`. Removed tracked files (resourcepacks, mods) are deleted locally by the pull; added/changed ones arrive via pull + `git lfs pull`.

## Release CI/CD

Push a tag `v*` (or run the workflow manually with a version):

```bash
git tag v1.2.0 && git push origin v1.2.0
```

The `Release` workflow builds both zips (`scripts/build-release.sh`) and attaches them to a GitHub Release.
