#!/usr/bin/env bash
set -euo pipefail

# Install Rust toolchain if not already present (Vercel build image)
if ! command -v rustup >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable
  export PATH="$HOME/.cargo/bin:$PATH"
fi

rustup target add wasm32-unknown-unknown

# Install trunk if not cached
if ! command -v trunk >/dev/null 2>&1; then
  cargo install --locked trunk
fi

trunk build --release
