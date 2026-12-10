# nodelink-glace

A Dockerized [NodeLink](https://github.com/PerformanC/NodeLink) (`v3.9.0`) configuration built for Lavalink v4-compatible Discord music bots, with YouTube and SoundCloud disabled.

## How Search and Playback Work

Default search and fallback resolution are ordered in `config.ts`:

1. `spotify` (metadata and URL resolution)
2. `deezer` (direct audio streaming when `arl` and `decryptionKey` are configured)
3. `jiosaavn` (direct audio streaming)
4. `gaana` (direct audio streaming)
5. `bandcamp` (direct audio streaming)

Apple Music (`amsearch:` / links), FloweryTTS (`ftts://`), HTTP streams, and other built-in NodeLink sources are also enabled. YouTube (`youtube`) and SoundCloud (`soundcloud`) are disabled.

During the Docker build, `patch-isrc.mjs` patches NodeLink so JioSaavn and Gaana ignore raw ISRC queries (preventing unrelated search matches during Spotify/Apple Music mirroring) and ensures Apple Music falls back to `title + author` when an ISRC lookup returns empty.

## Repository Files

| File | Purpose |
| --- | --- |
| `Dockerfile` | Clones NodeLink `v3.9.0`, installs dependencies, applies `patch-isrc.mjs`, and starts `src/index.ts`. |
| `config.ts` | NodeLink configuration (single-process mode, port `25582` or `$PORT`, disabled YouTube/SoundCloud). |
| `patch-isrc.mjs` | Build-time patch for ISRC fallback behavior in JioSaavn, Gaana, and Apple Music. |
| `application.yml` | Legacy Lavalink v4 configuration kept for reference (not used by the Docker image). |

## Environment Variables

Do not commit passwords, cookies, or keys into `config.ts`. Set them in your host's environment settings instead:

| Variable | Required | Description |
| --- | --- | --- |
| `NODELINK_SERVER_PASSWORD` | Recommended | Password clients send in the `Authorization` header. Falls back to `glace` if unset. |
| `NODELINK_SOURCES_DEEZER_ARL` | For Deezer audio | Deezer `arl` session cookie for direct MP3 streaming. |
| `NODELINK_SOURCES_DEEZER_DECRYPTIONKEY` | For Deezer audio | 16-character Deezer Blowfish decryption key. |
| `PORT` | Set by host | Listening port (defaults to `25582`). |

## Deploying on Render

1. Create a new **Web Service** in Render and connect this repository.
2. Select **Docker** as the runtime.
3. Add the environment variables listed above (`NODELINK_SERVER_PASSWORD`, `NODELINK_SOURCES_DEEZER_ARL`, `NODELINK_SOURCES_DEEZER_DECRYPTIONKEY`).
4. Deploy the service.

If you are on Render's free plan, the service spins down after 15 minutes without inbound HTTP traffic. You can keep it active by pinging `GET https://<your-service>.onrender.com/version` every 5 to 10 minutes with the `Authorization: <your-password>` header using a monitor such as UptimeRobot.

## Running Locally with Docker

```bash
docker build -t nodelink-glace .
docker run -p 25582:25582 \
  -e NODELINK_SERVER_PASSWORD=your_password \
  -e NODELINK_SOURCES_DEEZER_ARL=your_arl \
  -e NODELINK_SOURCES_DEEZER_DECRYPTIONKEY=your_16_char_key \
  nodelink-glace
```

## Bot Connection Settings

* **Host:** `your-service.onrender.com`
* **Port:** `443`
* **Secure (SSL/TLS):** `true`
* **Password:** value of `NODELINK_SERVER_PASSWORD`
