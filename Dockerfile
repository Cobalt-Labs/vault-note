# ── Stage 1: Build release Axum backend binary ───────────────────────────────
FROM rust:bookworm AS builder

WORKDIR /app

# Copy workspace manifests first for dependency caching
COPY Cargo.toml Cargo.lock ./
COPY backend/Cargo.toml backend/Cargo.toml
COPY frontend/Cargo.toml frontend/Cargo.toml

# Copy backend source (and a stub frontend lib/main so Cargo workspace resolves)
COPY backend backend
RUN mkdir -p frontend/src && printf 'fn main() {}\n' > frontend/src/main.rs

# Build release backend binary -> /app/target/release/backend
RUN cargo build --release -p backend

# ── Stage 2: Minimal runtime image ───────────────────────────────────────────
FROM debian:bookworm-slim AS runtime

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --create-home --shell /usr/sbin/nologin appuser

WORKDIR /app

COPY --from=builder /app/target/release/backend /app/backend

RUN chown -R appuser:appuser /app
USER appuser

ENV PORT=3000
EXPOSE 3000

CMD ["/app/backend"]
