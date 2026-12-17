# Kokoro-FastAPI — Railway wrapper
#
# Upstream: remsky/Kokoro-FastAPI v0.10.0 (Apache-2.0), 5.8k+ stars.
# An OpenAI-compatible text-to-speech API around the Kokoro-82M model:
# POST /v1/audio/speech with 50+ voices, streaming, SSML, caption
# timestamps, websocket routes, and a readalong web player at /.
# Single service, no database — the model and voice packs are baked
# into the upstream CPU image, so there is nothing to persist and no
# volume to mount.
#
# Pin: manifest-list digest for the v0.10.0 CPU tag. Digest-only FROM
# (no tag): Railpack fails to detect a Dockerfile whose FROM carries
# both a tag and a digest, so the digest-only form is required for
# redeploys to keep building (proven 2026-11-05, TimeTagger).
#
# Why this wrapper exists:
# - The stock entrypoint re-downloads the model on every boot
#   (DOWNLOAD_MODEL defaults to true) even though the weights are
#   already baked into the image. DOWNLOAD_MODEL=false skips that:
#   faster, deterministic boots with no Hugging Face dependency.
# - Upstream auth is API_KEYS, a JSON list — awkward to type into a
#   deploy form. The wrapper entrypoint accepts a plain API_KEY
#   variable and converts it to API_KEYS at boot. Leave API_KEY unset
#   and the API is open (web player works); set it and every API and
#   websocket route requires the key (/health and docs stay open,
#   the web player then cannot synthesize — upstream limitation).
# - API_LOG_LEVEL defaults to DEBUG upstream; INFO keeps Railway logs
#   readable. DEVICE_TYPE=cpu pins CPU inference (no GPU on Railway).
#
# PORT: the upstream entrypoint binds uvicorn to $PORT (default 8880),
# so Railway's injected PORT is honored and never hardcoded.
#
# Healthcheck is "/health" — upstream's own probe, 200
# unauthenticated even when API_KEYS is set. First boot loads the
# model into memory, so the healthcheck timeout is generous.
# No Docker HEALTHCHECK: Railway's external healthcheckPath is the
# probe.
#
# Memory: Kokoro-82M on CPU uses around 2.3 GB RSS (measured on Railway) with the model
# loaded. Hobby plan or above recommended; synthesis is CPU-bound
# and synchronous per worker (WEB_CONCURRENCY=1 upstream default).

# Kokoro-FastAPI v0.10.0 (CPU)
FROM ghcr.io/remsky/kokoro-fastapi-cpu@sha256:f54c5960c2b9387f6349080a9944f8bc7e8cdb98a4ef9238cb0b0f9ff9795f44

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/kokoro-fastapi"

ENV DOWNLOAD_MODEL=false \
    API_LOG_LEVEL=INFO \
    DEVICE_TYPE=cpu \
    HF_HUB_DISABLE_TELEMETRY=1

# --chmod: the upstream image runs as appuser, so a root-copied file
# cannot be chmodded in a RUN step (Operation not permitted).
COPY --chmod=755 entrypoint.sh /railway-entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/railway-entrypoint.sh"]
