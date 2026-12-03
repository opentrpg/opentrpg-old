# Deployment and operations

Guide to hosting your own server instance with Docker Compose: `postgres` (data) and `api`
(ASP.NET Core). The API listens directly on a host port and **you put your own reverse proxy in
front of it** (nginx, Caddy, Traefik...) with TLS; the Compose file does not start one. All the
domains and emails in the examples (`trpg.example.com`, `admin@example.com`) are fictitious: replace
them with your own in `deploy/.env`, which is in `.gitignore` and must never be committed to the
repository.

## Requirements

- A Linux host with **Docker Engine 24+** and the **Docker Compose v2** plugin (`docker compose version`).
- 1 vCPU, 1 GB of RAM and space for the database, the uploaded files (maps, PDFs, APK) and the backups.
- Your own reverse proxy with TLS (see [Reverse proxy](#reverse-proxy)) or a trusted LAN/VPN where
  you serve the API over HTTP.
- An SMTP server for the sign-up emails, password recovery and session reminders (any: your email
  provider, your own relay...).

## First start

```bash
cd deploy
cp .env.sample .env      # fill in every variable (none has a default value)
docker compose pull      # downloads the API image named in API_IMAGE
docker compose up -d
docker compose ps        # api and postgres must end up "healthy"
curl http://127.0.0.1:8080/health/ready
```

- `JWT_SECRET`: generate one with `openssl rand -base64 48`. It must be at least 32 characters long.
- `PUBLIC_URL` (required): the public URL your users use to reach the API through the reverse proxy,
  for example `https://trpg.example.com` (`http` or `https` scheme, no path and no trailing slash). It
  is the one used in the links of the emails (sign-up, password, reminders). The API does not start
  without it.
- **Initial administrator**: when the database has no users, open `https://trpg.example.com/admin`
  (your `PUBLIC_URL` plus `/admin`), fill in email, name and password and click «Create
  administrator». It only works **the first time**: as soon as a user exists, the page says the
  instance is already set up. Then sign in to the app with those details and create the rest of the
  users from there. Do it right after starting the instance: until the first user exists, that page is
  open to anyone who reaches the URL.
- **Database migrations are applied automatically** when the API starts
  (`Database__AutoMigrate=true`), as is the import of the SRD catalogue.

## `.env` variables

| Variable | Purpose |
|----------|----------------|
| `API_IMAGE` | API image in GitHub Packages (`:latest` or a fixed version `:<version>`, both published only by the tag release workflow). For one built locally: `docker build -t opentrpg-api:local ../server` and `API_IMAGE=opentrpg-api:local` |
| `API_BIND`, `API_PORT` | Host address and port the API listens on (`127.0.0.1` only for a local proxy; `0.0.0.0` to expose it on the LAN/VPN) |
| `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` | Database |
| `DB_AUTO_MIGRATE` | Apply the migrations when the API starts (`true`) |
| `ASPNETCORE_ENVIRONMENT` | `Production` (JSON logs) or `Development` (readable logs, more detail) |
| `HTTP_LOGGING` | `true` logs every HTTP request and response with its JSON bodies; for diagnostics only (see [Logs and health](#logs-and-health)) |
| `PUBLIC_URL` | Public URL of the API behind your reverse proxy (required, no path and no trailing slash). Used in the links of the emails |
| `JWT_SECRET` | Signs the tokens and the attendance links (minimum 32 characters) |
| `DEFAULT_TIME_ZONE` | IANA time zone of new campaigns (each campaign can change it in its settings) |
| `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_FROM_ADDRESS` | Outgoing email. Port `465` = implicit TLS, `587` = STARTTLS (detected from the port). The sender must be authorised for the account |
| `SMTP_CHECK_REVOCATION` | Check revocation (CRL/OCSP) of the SMTP certificate. `false` with your own CA that does not publish a CRL (otherwise sending fails with `unable to get certificate CRL`); the chain and the host are always validated |
| `CA_BUNDLE_HOST_PATH`, `SSL_CERT_FILE` | PEM file on the host with your own CA and the path where it is mounted in the container, which `SSL_CERT_FILE` points to (leave the system bundle if you have no CA of your own) |

### Optional settings

They have a sensible value inside the image. To change them, add the environment variable to the
`api` service in `docker-compose.yml`:

| Environment variable | Default | Purpose |
|---------------------|-------------|----------------|
| `Logging__LogLevel__Default` | `Information` | Minimum log level: `Trace`, `Debug`, `Information`, `Warning`, `Error` |
| `FileStorage__MaxUploadMegabytes` | `200` | Maximum upload size (see [Upload limits](#upload-limits)) |
| `Reminders__Enabled`, `Reminders__PollSeconds` | `true`, `60` | Sending of session reminders and how often they are checked |
| `Smtp__Security` | `Auto` | `Auto`, `SslOnConnect`, `StartTls` or `None` |
| `Smtp__FromName` | `OpenTRPG` | Sender name |
| `SSL_CERT_DIR` | — | Alternative to `SSL_CERT_FILE`: PEM directory processed with `openssl rehash` |
| `BACKUP_RETENTION_DAYS` (in `.env`) | `14` | Days `backup.sh` keeps the backups |

Each reminder is computed in its campaign's time zone, and the DM adjusts the notice times (24 h and
2 h before by default) in the campaign settings.

## Email with your own SMTP

The API sends the sign-up, password recovery and reminder emails with MailKit. With
`SMTP_PORT=465` it connects with implicit TLS; with `587` it uses STARTTLS.

If your mail server presents a certificate signed by **your own CA**, the container must trust it.
.NET on Linux honours the standard OpenSSL variables, so it is enough to mount the file and point
the variable at it:

```bash
# .env
CA_BUNDLE_HOST_PATH=/path/to/your/ca.pem
```

The Compose file mounts it at the path in `SSL_CERT_FILE`.

Alternative with a directory: `SSL_CERT_DIR=/certs` with the PEMs processed by `openssl rehash /certs`
(the names must be the hashes that command generates). Certificate validation is never disabled.

Quick test after starting: create a user from the app or request a password recovery email («Recover
password»); if sending fails, `docker compose logs api | grep -i smtp` shows the reason.

## Reverse proxy

The API listens on `http://API_BIND:API_PORT` (`127.0.0.1:8080` by default). A single block in your
nginx exposes it with TLS; you manage the certificates as with any other site (certbot, your
internal CA, etc.):

```nginx
# In the http block (e.g. /etc/nginx/conf.d/websocket-map.conf): "upgrade" only when the client
# asks for it, so that the remaining requests keep closing the connection normally.
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      close;
}

server {
    listen 443 ssl;
    http2 on;
    server_name trpg.example.com;

    ssl_certificate     /path/to/fullchain.pem;
    ssl_certificate_key /path/to/privkey.pem;

    # Equal to or greater than the API upload limit (200 MB by default).
    client_max_body_size 200m;

    # Optional: the API already gzips its JSON answers (see "Compression" below).
    # gzip on;
    # gzip_types application/json application/problem+json;

    location / {
        proxy_pass         http://127.0.0.1:8080;
        proxy_http_version 1.1;
        # The API uses Host and X-Forwarded-* for the right scheme and host in its logs;
        # the links in the emails come from PUBLIC_URL.
        proxy_set_header   Host              $http_host;
        proxy_set_header   X-Forwarded-Host  $http_host;
        proxy_set_header   X-Forwarded-Proto $scheme;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }

    # Real-time hub (SignalR) on its own path: WebSocket with long timeouts.
    # If your nginx is older than 1.25 and does not support WebSocket over HTTP/2, it does not matter:
    # the client negotiates HTTP/1.1 for this path.
    location /hubs/ {
        proxy_pass         http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header   Host              $http_host;
        proxy_set_header   X-Forwarded-Host  $http_host;
        proxy_set_header   X-Forwarded-Proto $scheme;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_set_header   Upgrade           $http_upgrade;
        proxy_set_header   Connection        $connection_upgrade;
        proxy_buffering    off;
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
    }
}
```

Everything goes under `location /`: besides `/api`, the API serves at the root the password pages
(`/set-password`), the attendance pages (`/sessions/{id}`), the first-administrator creation page
(`/admin`) and Swagger (`/swagger`). If the proxy runs on another machine, set `API_BIND=0.0.0.0` and
point `proxy_pass` at the host's IP.

**Real time**: the app receives the campaign events (rests, damage, DM messages...) over SignalR at
`/hubs/campaign`. The `Upgrade`/`Connection` headers above allow WebSocket; if the proxy does not
negotiate it, SignalR falls back on its own to Server-Sent Events or long polling, which work without
changing anything but with more latency and more requests. Caddy forwards WebSocket with no extra
configuration. After a dropped connection the server replays to the app what it missed from the last
256 events of the campaign within 60 minutes (`Realtime__ReplayEvents`, `Realtime__ReplayMinutes`);
older or across an API restart, the app reloads the campaign.

**Request limits and diagnostics**: each user can have 5 open connections to the hub at once
(`Realtime__MaxConnectionsPerUser`) and 30 connection attempts per minute (`RateLimits__Hub__PermitLimit`,
per user or per IP if there is no session; polls on an already open connection do not count). Login
allows 10 attempts per minute per IP (`RateLimits__Login__PermitLimit`) and another 10 per account,
whatever the IP (`RateLimits__LoginAccount__PermitLimit`); the window is changed with
`…__WindowSeconds`. When exceeded, the API answers `429` with `Retry-After`. The per-IP limit uses the
IP the proxy sends in `X-Forwarded-For` (without that header all clients would share the proxy's IP);
since that header can be forged, the per-account limit is the one that really protects each password.
To change a value, add the variable to the `environment` block of `api` in `docker-compose.yml`. The
app's «Server → Test connection» screen checks the API, the session, the hub through the proxy and the
transport used (`GET /api/v1/realtime/status`); if it is not WebSockets, check `Upgrade`/`Connection`.

**Compression**: the API already gzips its JSON answers when the client asks for it
(`Accept-Encoding: gzip`, which the app sends), except the `/api/v1/auth/*` answers that carry tokens
(BREACH). Compressing in the proxy is optional: the commented `gzip on; gzip_types application/json
application/problem+json;` lines in nginx, or `encode gzip` inside the Caddy site block. Neither proxy
compresses again an answer that already has `Content-Encoding`, but both would also compress the
token answers that the API leaves plain, so leaving them off is the safer choice.

**Own CA or self-signed certificate**: the Android app trusts the user certificates on the device.
Install your CA in Settings → Security → User credentials (or pin the certificate fingerprint from
the app's «Server» screen). With Caddy, `reverse_proxy 127.0.0.1:8080` inside its site block is
enough.

**LAN or VPN without TLS**: you can do without the proxy and expose the API directly with
`API_BIND=0.0.0.0`; without a proxy, set that address in `PUBLIC_URL` (e.g. `http://192.0.2.10:8080`)
for the links. Do not do this on the Internet: passwords and tokens would travel in clear text.

## Updating

```bash
cd deploy
./backup.sh                         # always before updating: migrations are not reversible
git pull

# Image published in GitHub Packages (ghcr.io/<owner>/opentrpg-api):
#   - :latest and :<version> → published only by the release workflow, when a v* tag is pushed
#     (<version> is the contents of the VERSION file; see "Versioning")
# Change API_IMAGE in .env if you want another tag, and then:
docker compose pull api
docker compose up -d
```

The API applies the **migrations automatically** on start; `docker compose logs api` shows the
result and `docker compose ps` must report `healthy` again.

The API refuses to start on a database whose migration history holds a migration it does not know,
with a message, and changes nothing; such a database is replaced by a new one. If the GHCR package
is private, run `docker login ghcr.io` first with a personal access token with the `read:packages`
scope.

## Logs and health

- The API logs go to the console as **compact JSON** (one event per line) with `RequestId` and
  `TraceId` on every event of a request; requests are summarised in one line (`RequestMethod`,
  `RequestPath`, `StatusCode`, `Elapsed`). The `/health*` probes are not logged. You can see them with
  `docker compose logs -f api`, for example with `jq`:

  ```bash
  docker compose logs --no-log-prefix api | jq -c 'select(.StatusCode >= 500)'
  docker compose logs --no-log-prefix api | jq -c 'select(.RequestId == "0HNXXXXXXXXXX")'
  ```

  The level is controlled with `Logging__LogLevel__Default` in the `api` service; after changing it,
  run `docker compose up -d api`.
- To see **every request and response in full** (method, path, query, status and JSON bodies, up to
  64 KB per body), set `HTTP_LOGGING=true` in `.env`, apply it with `docker compose up -d api` and
  follow the logs with `docker compose logs -f api`. Headers are not logged (the `Authorization` token
  never appears in the logs). It is a diagnostic mode: it multiplies the log volume and leaves in
  them the data players send, so set it back to `false` as soon as you are done.
- `GET /health`: the API responds (liveness). `GET /health/ready`: PostgreSQL also responds
  (readiness); it is the `healthcheck` of the `api` service in the compose file.
- Statistics for the administrator: `GET /api/v1/admin/stats` returns the API version, number of
  users (active and total), campaigns, characters, scheduled sessions, files (count and bytes) and
  the latest APK release:

  ```bash
  curl -fsS -H "Authorization: Bearer $TOKEN" https://trpg.example.com/api/v1/admin/stats
  ```

  (`$TOKEN` is obtained as explained in [Publishing an APK release](#publishing-an-apk-release).)

## Backups

`./backup.sh` saves to `deploy/backups/`:

- `opentrpg-<date>.sql.gz`: PostgreSQL dump (`pg_dump`).
- `files-<date>.tgz`: contents of the files volume (maps, portraits, PDFs, APK), with
  `docker run --rm -v opentrpg_files:/data ... tar czf`. The volume is called
  `<project>_files` and the project is `opentrpg` (the `name` field of the compose file); if you have
  renamed it, export `FILES_VOLUME=<name>` (check `docker volume ls`).

It deletes backups older than 14 days (`BACKUP_RETENTION_DAYS`). Schedule it in the host's cron and
copy `backups/` off the machine (another disk, `rsync`, object storage):

```cron
0 4 * * * /path/to/repo/deploy/backup.sh >> /var/log/opentrpg-backup.log 2>&1
```

### Restore

Pick a pair of backups (`opentrpg-X.sql.gz` and `files-X.tgz`, from the same date). To go back to the
state of the backup on a running installation:

```bash
cd deploy
POSTGRES_USER=opentrpg POSTGRES_DB=opentrpg        # the values from your .env
docker compose stop api

# Database: recreate it and load the dump
docker compose exec -T postgres psql -U "$POSTGRES_USER" -d postgres \
  -c "DROP DATABASE IF EXISTS $POSTGRES_DB" -c "CREATE DATABASE $POSTGRES_DB"
gunzip -c backups/opentrpg-X.sql.gz | docker compose exec -T postgres psql -U "$POSTGRES_USER" "$POSTGRES_DB"

# Files: empty the volume and extract the backup (as root; the image uses UID 1654)
docker run --rm -v opentrpg_files:/data -v "$PWD/backups:/backup" alpine:3.20 \
  sh -c 'find /data -mindepth 1 -delete && tar xzf /backup/files-X.tgz -C /data && chown -R 1654:1654 /data'

docker compose up -d
```

On a new machine: first do the [first start](#first-start) up to `docker compose up -d`, restore
with the commands above and check with `docker compose ps` and `GET /health/ready`. Use the same
`JWT_SECRET` as the original installation if you want to keep the attendance links already sent by
email.

## Rotating `JWT_SECRET`

```bash
openssl rand -base64 48            # copy the value to JWT_SECRET in .env
docker compose up -d api           # recreates the API with the new secret
```

With the new secret, the access tokens already issued stop being valid (15-minute lifetime; the app
obtains new ones automatically with its refresh token), and so do the **attendance links in the
emails already sent** (new reminders will carry valid links). To also close all sessions and force
everyone to sign in again:

```bash
docker compose exec -T postgres psql -U opentrpg opentrpg -c 'DELETE FROM "RefreshTokens"'
```

Rotate the secret if you suspect it has leaked and, periodically, on the dates you decide.

## Upload limits

The maximum size of a file (map, PDF, APK) is 200 MB by default and is enforced in two places that
must match:

1. **API**: `FileStorage__MaxUploadMegabytes` in the `api` service of the Compose file (200 by default). It answers `413` above it.
2. **Your reverse proxy**: `client_max_body_size` in nginx (Caddy does not limit by default). The proxy
   answers `413` before the request reaches the API.

To change it, edit both and apply: `docker compose up -d` and reload your proxy. Always leave the
proxy at the same value as the API or higher.

## Moving users and campaigns to another server

Users are exported and imported from Admin › Users (without passwords: they receive the sign-up
email again) and each campaign as an `.otrpg` file from its Settings, to be imported from Home on the
other server. The size of campaign files is limited by `Import__MaxCampaignArchiveMb` (512 by
default), `Import__MaxCampaignArchiveUncompressedMb` (2048) and `Import__MaxCampaignArchiveJsonMb`
(64); if you change them, also adjust your proxy's `client_max_body_size` for
`/api/v1/campaigns/import`. Full guide in
[`docs/export-import.md`](../docs/export-import.md).

## Content packs

The repository and the image only ship the SRD 5.1. To use subclasses, items, spells, races or
backgrounds from material you own in your instance, create a JSON **content pack** with the format of
[`docs/content-packs.md`](../docs/content-packs.md) and import it as an administrator:

- **From the app**: Administration → Packs → "Import pack". The list shows the version, the date
  and the counts; if the pack has errors, they are listed with their path
  (`items[3].modifiers[0].kind: ...`) and nothing is imported.
- **With `curl`** (with `$URL` and `$TOKEN` as in [Publishing an APK release](#publishing-an-apk-release)):

  ```bash
  curl --fail-with-body -X POST "$URL/api/v1/admin/content-packs" \
    -H "Authorization: Bearer $TOKEN" -F "file=@example-realms.json;type=application/json"
  ```

To check a pack before importing it, without a server, download `opentrpg-pack-validate` for your
system from the same GitHub release (`opentrpg-pack-validate-X.Y.Z-linux-x64` or `...-win-x64.exe`) and run
`opentrpg-pack-validate my-pack.json [--requires other-pack.json]`: it prints the same `path: message`
lines as the import and exits with `0` when the pack is valid. The release also attaches
`content-pack.schema.json` for editors that validate JSON as you type.

Re-importing a pack with the same `id` replaces its content (items keep their identifier, so
inventories do not break). Deleting it removes its content from the catalogue; the characters that
used it still load and the sheet marks it as "content unavailable".

Packs live in the database: the [backup](#backups) includes them and they are restored with it. Keep
the JSON files outside the repository (the `content-packs/` folder is in `.gitignore`) and **never
upload them** to a public repository: their content is usually copyrighted.

## Publishing an APK release

The app announces new versions by reading the repository's public releases on GitHub
(`GET https://api.github.com/repos/opentrpg/opentrpg/releases`, anonymous): if the highest one is
greater than the installed one, it offers to download the APK (Android) or the AppImage (Linux) in
the browser; inside the Flatpak it only links to the release page. It only checks when the user asks for it in **Profile → Check for updates** or, if they
turned on **Notify about new versions**, when opening the app at most once a day. No *secret* is
needed and nothing has to be uploaded to the server.

Each `v*` tag pushed to the repository produces, with the same version `X.Y.Z`:

- the GitHub release **`vX.Y.Z`** (**Releases** tab) with the APK signed with the keystore from the
  *secrets* of the repository's `release` environment (`ANDROID_KEYSTORE_BASE64`,
  `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`; the environment only
  admits `master` and `v*` tags); without a keystore it is signed with the debug key and marked as a
  prerelease; the same APK is kept as an artifact of the run;
- the Linux desktop AppImage, single-file Flatpak bundle (`flatpak install --user <file>`) and
  tarball, attached to the same release;
  session sounds use the system GStreamer (base plugins: Ogg and Opus) for the AppImage and the
  tarball, and the runtime's for the Flatpak, which may also play audio (PulseAudio) and show
  desktop notifications (`org.freedesktop.Notifications`); the build machine needs
  `libgstreamer1.0-dev` and `libgstreamer-plugins-base1.0-dev`;
- the content pack validator `opentrpg-pack-validate` for linux-x64 and win-x64 and
  `content-pack.schema.json`, attached to the same release;
- the image `ghcr.io/<owner>/opentrpg-api:X.Y.Z` (and `:latest`), which reports that version in
  `GET /api/v1/app/info`.

### Versioning

The version is maintained by hand in the `VERSION` file at the repository root, in semantic
versioning (`MAJOR.MINOR.PATCH`):

- To release, edit `VERSION`, merge the change, and push a tag `vX.Y.Z` that matches it exactly
  (`git tag v1.0.1 && git push origin v1.0.1`). The release workflow
  (`.github/workflows/release.yml`) refuses to publish if the tag and `VERSION` differ.
- Images and release assets are published only by that tag workflow. Pull requests run the full
  validation and pushes to `master` only build (`.github/workflows/ci.yml`); neither publishes
  anything.
- Image tags are `:<version>` (for example `:1.0.1`) and `:latest`.

In the APK, `versionName` is the semantic version and `versionCode` (`buildNumber`) is derived from
it, so it always grows with the version; the app compares `versionName` with the release tag to
announce updates.

Android does not update an installed app with an APK signed with a different key: when switching from
the debug key to your keystore (or vice versa) you must uninstall first.

To serve an APK from your own server (for example, an instance with no internet access), upload it
to the API, which offers it at `GET /api/v1/app/latest` and `GET /api/v1/app/download/{buildNumber}`;
the app itself looks for updates in the GitHub releases:

```bash
URL=https://trpg.example.com
# The access token lasts 15 minutes: request it right before using it.
TOKEN=$(curl -fsS -X POST "$URL/api/v1/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@example.com","password":"..."}' | jq -r .accessToken)

curl --fail-with-body -X POST "$URL/api/v1/admin/releases" \
  -H "Authorization: Bearer $TOKEN" \
  -F "file=@opentrpg-1.2.0.apk;type=application/vnd.android.package-archive" \
  --form-string "version=1.2.0" \
  --form-string "buildNumber=12" \
  --form-string "notes=Character sheet improvements" \
  --form-string "isMandatory=false"
```

- `version` is plain semver (`1.2.0`) and `buildNumber` an integer that grows with every build
  (the CI derives it from `VERSION`). Both must be unique: if repeated, it answers `409`.
- JSON with the `fileId` of an APK previously uploaded with `kind=AppRelease` to
  `POST /api/v1/files` is also accepted.
- `GET /api/v1/admin/releases` lists the releases and `DELETE /api/v1/admin/releases/{id}` deletes one
  (with its APK). `GET /api/v1/app/latest` answers `204` if there are none.
- The upload limit from the previous section also applies to the APK.

### Repository secrets for the CI

| Secret | Content |
|--------|-----------|
| `ANDROID_KEYSTORE_BASE64` | (recommended) Signing keystore in base64 (`base64 -w0 upload-keystore.jks`). Without it the APK is signed with the debug key |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Key alias |
| `ANDROID_KEY_PASSWORD` | Key password |

Create the keystore only once:

```bash
keytool -genkeypair -v -keystore upload-keystore.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
base64 -w0 upload-keystore.jks   # value of ANDROID_KEYSTORE_BASE64
```

Keep the keystore and its passwords outside the repository: if you lose it you will not be able to
publish updates that Android accepts over the already installed app.

### APK signing in Gradle

The CI writes `app/android/key.properties` (ignored by git) and the keystore to
`app/android/app/upload-keystore.jks`, and fails if `app/android/app/build.gradle.kts` does not read
that file. The `release` signing configuration in that file must be:

```kotlin
import java.io.FileInputStream
import java.util.Properties

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // ...
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
    buildTypes {
        release {
            // Without key.properties (local builds) it is signed with the debug key.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}
```

(`import` goes at the top of the file, before `plugins { ... }`.) To generate a keystore:
`keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`.

