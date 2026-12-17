# Kokoro-FastAPI

OpenAI-compatible text-to-speech API around the Kokoro-82M model, running on CPU: `POST /v1/audio/speech` with 50+ voices, streaming, SSML, caption timestamps, websocket routes, and a readalong web player. This template deploys [remsky/Kokoro-FastAPI](https://github.com/remsky/Kokoro-FastAPI) v0.10.0 pinned by digest — model and voices baked into the image, zero-field deploy form, no database and no volume to manage.

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/kokoro-fastapi?utm_campaign=kokoro-fastapi)

![Kokoro-FastAPI web player](assets/kokoro-webui.png)

*Screenshot: upstream web player (remsky/Kokoro-FastAPI).*

## Deploy and Host

One service, no companions. The wrapper pins the upstream CPU image by digest, skips the stock entrypoint's redundant per-boot model re-download (weights are already baked in), pins CPU inference, and quiets the default DEBUG logging. Railway's injected `$PORT` is honored on every boot; healthcheck is upstream's unauthenticated `GET /health`.

First boot loads the model into memory — give it a minute before the first synthesis. Expect roughly 2.3 GB RAM with the model loaded (measured); Hobby plan or above required — small 0.5–1 GB plans will OOM. Synthesis is CPU-bound and synchronous per worker.

## Why Deploy

- **Drop-in OpenAI speech API** — point any OpenAI TTS client at your Railway domain; `model: "kokoro"`, pick a voice, get audio back.
- **50+ voices, many languages** — American/British English, Spanish, French, Hindi, Italian, Japanese, Portuguese, Chinese, with voice blending and SSML.
- **Web player included** — try voices in the browser at `/web/` before wiring up code; interactive API docs at `/docs`.
- **Private by default option** — set an `API_KEY` variable after deploying and every API/websocket route requires it.
- **Pinned and verified** — digest-pinned image, e2e-tested on the real one-click install path (health, web player assets, speech synthesis read-back).

## Common Use Cases

- **Narration pipelines** — voiceovers for videos, podcasts, and audiobooks without per-character API bills.
- **App voice features** — read-aloud, accessibility, and voice replies behind your own endpoint.
- **Agent speech output** — give an LLM agent a voice through the OpenAI-compatible route or websockets.
- **Prototyping** — test TTS flows locally-priced before committing to a hosted provider.

## Configuration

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

Baked into the image and not form fields: `DOWNLOAD_MODEL=false` (weights are baked in), `DEVICE_TYPE=cpu`, `API_LOG_LEVEL=INFO`, `PORT` from Railway. Full upstream reference: [docs/configuration.md](https://github.com/remsky/Kokoro-FastAPI/blob/master/docs/configuration.md).

### Deployment Dependencies

| Setting | Value |
| --- | --- |
| Runtime | Python/FastAPI (official Kokoro-FastAPI v0.10.0 CPU image) |
| Plan | Hobby or above; ~2.3 GB RAM with the model loaded (measured) |
| Port | Railway's injected `$PORT`, honored on every boot |
| Persistence | None needed — model and voices are baked into the image |
| Healthcheck | `GET /health` (unauthenticated; long timeout for first-boot model load) |
| Upstream | `remsky/Kokoro-FastAPI` v0.10.0, Apache-2.0 |
