#!/usr/bin/env bash
# =====================================================================
# wsl-clean.sh — Deep cleanup inside a WSL2 distro to maximize compaction
# Run as root inside the distro: sudo ./wsl-clean.sh [--docker-prune] [--aggressive]
# Safe to run repeatedly. Non-fatal if a tool is missing.
# =====================================================================

set -euo pipefail

DOCKER_PRUNE=0
AGGRESSIVE=0

for arg in "$@"; do
  case "$arg" in
    --docker-prune) DOCKER_PRUNE=1 ;;
    --aggressive)   AGGRESSIVE=1   ;;
    *) echo "Unknown arg: $arg" >&2; exit 2 ;;
  esac
done

echo "== WSL in-distro cleanup starting (root required) =="

export DEBIAN_FRONTEND=noninteractive

pm_detect() {
  if command -v apt >/dev/null 2>&1; then echo apt; return; fi
  if command -v dnf >/dev/null 2>&1; then echo dnf; return; fi
  if command -v zypper >/dev/null 2>&1; then echo zypper; return; fi
  if command -v pacman >/dev/null 2>&1; then echo pacman; return; fi
  echo none
}

PM=$(pm_detect)
echo "Package manager: $PM"

case "$PM" in
  apt)
    apt-get update -y || true
    apt-get autoremove -y || true
    apt-get autoclean -y || true
    apt-get clean || true
    if [[ $AGGRESSIVE -eq 1 ]]; then
      rm -rf /var/lib/apt/lists/* || true
    fi
    ;;
  dnf)
    dnf -y autoremove || true
    dnf -y clean all || true
    ;;
  zypper)
    zypper -n rm --clean-deps $(zypper pa --orphaned | awk '/^i/ {print $5}') 2>/dev/null || true
    zypper -n clean --all || true
    ;;
  pacman)
    yes | pacman -Sc || true
    ;;
  none) echo "No known package manager detected; skipping package cache cleanup." ;;
esac

# Language/runtime caches
command -v pip  >/dev/null 2>&1 && pip  cache purge || true
command -v pip3 >/dev/null 2>&1 && pip3 cache purge || true
command -v npm  >/dev/null 2>&1 && npm  cache clean --force || true
command -v yarn >/dev/null 2>&1 && yarn cache clean || true
command -v pnpm >/dev/null 2>&1 && pnpm store prune || true
command -v gem  >/dev/null 2>&1 && gem cleanup -q || true
command -v go   >/dev/null 2>&1 && go clean -cache -modcache || true
command -v conda >/dev/null 2>&1 && conda clean -a -y || true
command -v cargo >/dev/null 2>&1 && rm -rf ~/.cargo/registry ~/.cargo/git || true

# User caches
rm -rf ~/.cache/* 2>/dev/null || true

# Logs
if command -v journalctl >/dev/null 2>&1; then
  journalctl --vacuum-time=3d || true
fi
find /var/log -type f -name "*.log" -size +10M -exec truncate -s 0 {} \; 2>/dev/null || true
find /var/cache -type f -size +10M -delete 2>/dev/null || true

# Docker inside the distro (not Docker Desktop)
if [[ $DOCKER_PRUNE -eq 1 ]] && command -v docker >/dev/null 2>&1; then
  if timeout 10 docker version >/dev/null 2>&1; then
    echo "Pruning Docker images/volumes..."
    docker system prune -a -f --volumes || true
  fi
fi

# Trim free space (helps the host compact the VHDX)
if command -v fstrim >/dev/null 2>&1; then
  fstrim -av || true
fi

# Optionally defragment ext4 to improve compaction (if available)
if command -v e4defrag >/dev/null 2>&1; then
  e4defrag / || true
fi

# Zero-fill free space to maximize VHDX compaction on Windows
ZEROTMP="/zero.fill"
( dd if=/dev/zero of="${ZEROTMP}" bs=64M conv=fsync status=none || true )
sync || true
rm -f "${ZEROTMP}" || true
sync || true

echo "== WSL in-distro cleanup completed. You can now run the Windows compaction script =="
