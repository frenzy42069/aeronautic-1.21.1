#!/usr/bin/env bash
# Update this Prism instance in place from its git remote.
# Run from anywhere inside the instance folder:  bash scripts/update.sh
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "Not a git repository."; exit 1; }
cd "$ROOT"

# Client config overrides (minecraft/config-local/) win over pulled defaults.
apply_overrides() {
  if [ -d minecraft/config-local ]; then
    cp -a minecraft/config-local/. minecraft/config/
    echo "Applied config-local overrides onto minecraft/config/."
  fi
}

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
git fetch --prune origin

BEHIND="$(git rev-list --count "HEAD..origin/$BRANCH" 2>/dev/null || echo 0)"
if [ "$BEHIND" -eq 0 ]; then
  echo "Already up to date ($BRANCH @ $(git rev-parse --short HEAD))."
  apply_overrides
  exit 0
fi

echo "Updating: $BEHIND new commit(s) on origin/$BRANCH"

DIRTY="$(git status --porcelain --untracked-files=no)"
STASHED=0
if [ -n "$DIRTY" ]; then
  echo "Local changes to tracked files — stashing:"
  echo "$DIRTY"
  git stash push -m "update.sh auto-stash $(date +%Y-%m-%dT%H:%M:%S)"
  STASHED=1
fi

if git pull --ff-only; then
  echo "Fast-forward to $(git rev-parse --short HEAD)."
else
  echo "Fast-forward failed (diverged) — merging."
  git pull --no-edit || { echo "Merge conflict — resolve manually, then rerun."; exit 1; }
fi

if [ "$STASHED" -eq 1 ]; then
  if git stash pop; then
    echo "Local changes restored."
  else
    echo "Stash pop conflicted — keeping remote version of tracked files."
    git checkout -- . || true
    git stash drop || true
  fi
fi

# LFS objects for large binaries (big resourcepacks / mods)
if [ -f .gitattributes ] && grep -q 'filter=lfs' .gitattributes; then
  if ! command -v git-lfs >/dev/null 2>&1; then
    # Bootstrap a portable git-lfs into ~/.local/bin — no sudo needed.
    mkdir -p "$HOME/.local/bin"
    case "$(uname -s)" in
      Linux)  LFS_URL="https://github.com/git-lfs/git-lfs/releases/download/v3.8.1/git-lfs-linux-amd64-v3.8.1.tar.gz"; LFS_KIND=tgz;;
      Darwin) LFS_URL="https://github.com/git-lfs/git-lfs/releases/download/v3.8.1/git-lfs-darwin-amd64-v3.8.1.zip";   LFS_KIND=zip;;
      *)      LFS_URL="";;
    esac
    if [ -n "$LFS_URL" ] && command -v curl >/dev/null 2>&1; then
      echo "Bootstrapping git-lfs into ~/.local/bin (once)..."
      tmp="$(mktemp)"
      curl -fsSL "$LFS_URL" -o "$tmp" || true
      case "$LFS_KIND" in
        tgz) tar xzf "$tmp" -C "$HOME/.local/bin" --strip-components=1 git-lfs 2>/dev/null || true;;
        zip) unzip -q -j "$tmp" git-lfs -d "$HOME/.local/bin" 2>/dev/null || true;;
      esac
      rm -f "$tmp"
      export PATH="$HOME/.local/bin:$PATH"
    fi
  fi
  if command -v git-lfs >/dev/null 2>&1; then
    git lfs pull || echo "git lfs pull failed — run: git lfs install && git lfs pull"
  else
    echo "WARNING: repo uses Git LFS but git-lfs could not be bootstrapped."
    echo "  Install git-lfs, then run: git lfs install && git lfs pull"
  fi
fi

apply_overrides
echo "Done. Launch the instance in Prism to apply."
