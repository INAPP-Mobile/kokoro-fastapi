# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/kokoro-fastapi?utm_campaign=kokoro-fastapi)

![Kokoro-FastAPI web player](https://raw.githubusercontent.com/INAPP-Mobile/kokoro-fastapi/main/assets/kokoro-webui.png)

Kokoro-FastAPI is an OpenAI-compatible text-to-speech API around the Kokoro-82M model (5.8k+ GitHub stars, Apache-2.0): `POST /v1/audio/speech` with 50+ voices, streaming, SSML, caption timestamps, websocket routes, and a readalong web player. This template deploys v0.10.0 pinned by digest on CPU — model and voices baked into the image, zero-field deploy form, no database and no volume to manage.

## About Hosting

This template wraps the official upstream CPU image (`ghcr.io/remsky/kokoro-fastapi-cpu` v0.10.0), pinned by digest. The stock entrypoint re-downloads the model on every boot even though the weights are baked in; this wrapper skips that, pins CPU inference, and quiets the default DEBUG logging, so boots are fast and deterministic with no Hugging Face dependency.

What gets deployed:

- **kokoro-fastapi** — Kokoro-FastAPI v0.10.0, image pinned by digest, model and voice packs baked in
- **Web player** — try voices in the browser at `/web/`; interactive API docs at `/docs`
- **Zero-field form** — nothing to fill in; optional `API_KEY` lockdown can be set on the service after deploying
- **No persistence needed** — stateless synthesis, nothing to back up or migrate

First boot loads the model into memory — give it a minute before the first synthesis. Expect roughly 2.3 GB RAM with the model loaded (measured); Hobby plan or above required — small 0.5–1 GB plans will OOM. Synthesis is CPU-bound and synchronous per worker.

## Why Deploy

- **Drop-in OpenAI speech API** — point any OpenAI TTS client at your Railway domain; `model: "kokoro"`, pick a voice, get audio back.
- **50+ voices, many languages** — American/British English, Spanish, French, Hindi, Italian, Japanese, Portuguese, Chinese, with voice blending and SSML.
- **Private by default option** — set an `API_KEY` variable after deploying and every API/websocket route requires it.
- **Pinned and verified** — digest-pinned image, e2e-tested on the real one-click install path (health, web player assets, speech synthesis read-back).

## Common Use Cases

- **Narration pipelines** — voiceovers for videos, podcasts, and audiobooks without per-character API bills.
- **App voice features** — read-aloud, accessibility, and voice replies behind your own endpoint.
- **Agent speech output** — give an LLM agent a voice through the OpenAI-compatible route or websockets.
- **Prototyping** — test TTS flows before committing to a hosted provider.

## Dependencies for

| Setting | Value |
| --- | --- |
| Runtime | Python/FastAPI (official Kokoro-FastAPI v0.10.0 CPU image) |
| Plan | Hobby or above; ~2.3 GB RAM with the model loaded (measured) |
| Port | Railway's injected `$PORT`, honored on every boot |
| Persistence | None needed — model and voices are baked into the image |
| Healthcheck | `GET /health` (unauthenticated; long timeout for first-boot model load) |
| Upstream | `remsky/Kokoro-FastAPI` v0.10.0, Apache-2.0 |

### Deployment Dependencies

The deploy form is zero-field. All variables below are optional and can be set on the service after deploying.

| Variable | Value | Notes |
| --- | --- | --- |
| `API_KEY` | *(unset)* | Optional. When set, API and websocket routes require `Authorization: Bearer YOUR_KEY`; `/health` and docs stay open. Note the web player sends no key, so it cannot synthesize once a key is set (upstream limitation). |
| `DEFAULT_VOICE` | `af_heart` | Optional. Voice used when a request omits one; also preselected in the web player. |
| `API_KEYS` | *(unset)* | Optional upstream JSON-list form, e.g. `["key-one","key-two"]`. Wins over `API_KEY` when both are set. |
| `WEB_CONCURRENCY` | `1` | Optional. Uvicorn workers; inference is synchronous and each extra worker loads its own model copy — raise only with RAM to spare. |
| `ENABLE_WEB_PLAYER` | `true` | Optional. Serve the browser UI at `/web/`. |
| `CORS_ORIGINS` | `["*"]` | Optional. Allowed browser origins; narrow this if only your own frontend should call the API. |
| `MAX_INPUT_LENGTH` | `1000000` | Optional. Max characters of text per request. |

Baked into the image and not form fields: `DOWNLOAD_MODEL=false` (weights are baked in), `DEVICE_TYPE=cpu`, `API_LOG_LEVEL=INFO`, `PORT` from Railway.
