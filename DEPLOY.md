# Deploy Neon Nexus backend (Fly.io or Render)

This guide gets your Serverpod backend (Neon Nexus) **publicly reachable**. Choose **Option A (Fly.io)** if you can add a payment method, or **Option B (Render)** for no card required.

---

# Option A: Fly.io (free tier with card on file)

## What you get

- **Backend URL:** `https://neon-nexus-server.fly.dev` (or your chosen app name)
- **Free tier:** Fly gives ~$5/month credit; this setup fits within it (Postgres + 1 small VM, optional Redis).
- **HTTPS** and a stable hostname for your Flutter app.

## Prerequisites

- [Fly CLI (flyctl)](https://fly.io/docs/hackers/install-flyctl/) installed and logged in: `fly auth login`
- Docker (already used for local Postgres/Redis)

## 1. Create the Fly app (first time only)

From the **server** project root:

```bash
cd neon_nexus_server
fly launch --no-deploy
```

- When asked “Copy configuration from an existing app?”, choose **No**.
- Pick an **organization** (your account).
- If asked for an app name, use e.g. `neon-nexus-server` (or leave default).
- **Do not** add a Postgres or Redis here; we’ll add them in the next steps.

This creates/updates `fly.toml`. The repo’s `fly.toml` is already set for production and free-tier-friendly options.

## 2. Create Postgres (free tier)

```bash
fly postgres create --name neon-nexus-db --region ord --initial-cluster-size 1 --vm-size shared-cpu-1x --volume-size 1
```

- Choose a **region** (e.g. `ord`).
- When it finishes, **attach** it to your app:

```bash
fly postgres attach neon-nexus-db
```

Attach will set `DATABASE_URL` and related secrets on your app. Serverpod also needs individual env vars, so we’ll set those in the next step.

## 3. Get database connection details

After attach, Fly sets a **DATABASE_URL** secret on your app (e.g. `postgres://user:password@hostname:5432/dbname`). Serverpod expects separate vars, so use either:

- **Option A:** In [Fly Dashboard](https://fly.io/dashboard) → your Postgres app → copy the **host** (e.g. `neon-nexus-db.flycast`). The username is usually `postgres`, database `postgres`, port `5432`. Set the password from the Postgres app’s secrets or the URL.
- **Option B:** Parse `DATABASE_URL`: host, port, database name, user, and password. Use those in the next step for `SERVERPOD_DATABASE_*` and `SERVERPOD_PASSWORD_database`.

## 4. Set Serverpod secrets and config

Set **production** config via secrets (never commit these). Replace placeholders with the Postgres values from step 3 and **strong random passwords** for production.

```bash
fly secrets set \
  SERVERPOD_PASSWORD_database="YOUR_POSTGRES_PASSWORD" \
  SERVERPOD_PASSWORD_serviceSecret="YOUR_SERVICE_SECRET_AT_LEAST_20_CHARS" \
  SERVERPOD_DATABASE_HOST="neon-nexus-db.flycast" \
  SERVERPOD_DATABASE_PORT="5432" \
  SERVERPOD_DATABASE_NAME="postgres" \
  SERVERPOD_DATABASE_USER="postgres" \
  -a neon-nexus-server
```

Notes:

- **SERVERPOD_DATABASE_HOST:** For a Fly Postgres app named `neon-nexus-db`, the **private** hostname is usually `neon-nexus-db.flycast` (see [Fly private networking](https://fly.io/docs/reference/private-networking/)). Use the value Fly shows for your Postgres app.
- **SERVERPOD_PASSWORD_database:** The Postgres password (from attach or from the Postgres app’s secrets).
- **SERVERPOD_PASSWORD_serviceSecret:** Generate a long random string (e.g. `openssl rand -base64 32`). Required for Serverpod.

Optional – Redis (if you use it in production):

- Either create a small Redis (e.g. [Fly Redis](https://fly.io/docs/reference/redis/) or Upstash) and set:

```bash
fly secrets set \
  SERVERPOD_REDIS_ENABLED="true" \
  SERVERPOD_REDIS_HOST="your-redis-host.flycast" \
  SERVERPOD_REDIS_PORT="6379" \
  SERVERPOD_PASSWORD_redis="YOUR_REDIS_PASSWORD" \
  -a neon-nexus-server
```

- Or leave Redis disabled (default in many Serverpod configs) and don’t set these.

First deploy – run migrations:

```bash
fly secrets set SERVERPOD_APPLY_MIGRATIONS="true" -a neon-nexus-server
```

(Remove or set to `false` after the first successful deploy so you don’t run migrations on every restart.)

## 5. Deploy the backend

```bash
fly deploy -a neon-nexus-server
```

When the deploy finishes, open:

- **API / Web:** `https://neon-nexus-server.fly.dev`

(Replace `neon-nexus-server` with your app name if different.)

Then see **Point your Flutter app at the live backend** below.

## 7. Optional: no cold starts (always-on VM)

By default, `fly.toml` is set to scale to zero when idle (`min_machines_running = 0`) to save credit. If you want the backend always warm:

- In `fly.toml`, set `min_machines_running = 1` under `[http_service]`.
- This uses more of your $5/month credit but avoids cold starts.

## 8. Troubleshooting (Fly)

- **Build fails (e.g. `/runtime/` not found):** Some Dart Docker images don’t expose `/runtime/`. You can switch the Dockerfile to copy the full Dart runtime or use a base image that includes it; see [Dart Docker docs](https://github.com/dart-lang/dart-docker).
- **Can’t connect to Postgres:** Ensure the app and Postgres are in the same Fly organization/region and you’re using the **internal** hostname (e.g. `*.flycast`).
- **502 Bad Gateway:** Check logs: `fly logs -a neon-nexus-server`. Ensure the server listens on `0.0.0.0` and the port in `fly.toml` (`internal_port`) matches your server (8080).

---

# Option B: Render (no card required)

Use this if you don’t want to add a payment method. **Limitations:** Free Postgres expires after **30 days** (you can upgrade to keep it). Free web services spin down after 15 minutes of inactivity and take ~1 minute to wake on the next request.

## What you get

- **Backend URL:** `https://neon-nexus-server.onrender.com` (or your service name)
- **No credit card** required to start.
- **HTTPS** and a stable hostname for your Flutter app.

## Prerequisites

- A [Render](https://render.com) account (sign up with GitHub/GitLab/Bitbucket).
- Your `neon_nexus` repo pushed to GitHub (or GitLab/Bitbucket) so Render can connect it.

## 1. Create a PostgreSQL database on Render

1. Go to [Render Dashboard](https://dashboard.render.com) → **New +** → **PostgreSQL**.
2. Set **Name** (e.g. `neon-nexus-db`), **Database**, **User**, **Region** (e.g. Oregon or Singapore).
3. Choose **Free** instance type.
4. Click **Create Database**.
5. Wait until the DB is **Available**. Open it and note:
   - **Internal Database URL** (use this for the web service; it looks like `postgres://user:password@hostname/dbname`).
   - Or copy **Host**, **Port**, **Database**, **User**, **Password** from the “Info” / “Connections” tab.

**Important:** Free Postgres expires after 30 days. Before it expires, upgrade to a paid plan or export data and create a new free DB.

## 2. Create a Web Service (Docker) on Render

1. **New +** → **Web Service**.
2. **Connect** the repo that contains `neon_nexus_server` (e.g. your `neon_nexus` monorepo).
3. Configure:
   - **Name:** `neon-nexus-server` (or any name; this becomes `https://<name>.onrender.com`).
   - **Region:** Same as your Postgres (e.g. Oregon).
   - **Branch:** `main` (or your default branch).
   - **Root Directory:** `neon_nexus_server` (so Render uses the folder with `Dockerfile` and `config/`).
   - **Runtime:** **Docker**.
   - **Dockerfile Path:** `Dockerfile` (or leave blank if it’s in the root of `neon_nexus_server`).
   - **Instance Type:** **Free**.

4. **Port:** Set to **8080** (Serverpod API listens on 8080).

5. **Environment variables** (Add one by one or paste; use **Internal Database URL** from step 1 to fill host/user/password):

   | Key | Value |
   |-----|--------|
   | `SERVERPOD_RUN_MODE` | `production` |
   | `SERVERPOD_SERVER_ROLE` | `monolith` |
   | `SERVERPOD_LOGGING_MODE` | `normal` |
   | `SERVERPOD_API_SERVER_PUBLIC_HOST` | `neon-nexus-server.onrender.com` (or your service URL) |
   | `SERVERPOD_API_SERVER_PUBLIC_PORT` | `443` |
   | `SERVERPOD_API_SERVER_PUBLIC_SCHEME` | `https` |
   | `SERVERPOD_WEB_SERVER_PUBLIC_HOST` | `neon-nexus-server.onrender.com` |
   | `SERVERPOD_WEB_SERVER_PUBLIC_PORT` | `443` |
   | `SERVERPOD_WEB_SERVER_PUBLIC_SCHEME` | `https` |
   | `SERVERPOD_DATABASE_HOST` | *(from Internal Database URL: hostname)* |
   | `SERVERPOD_DATABASE_PORT` | `5432` |
   | `SERVERPOD_DATABASE_NAME` | *(from URL: database name)* |
   | `SERVERPOD_DATABASE_USER` | *(from URL: user)* |
   | `SERVERPOD_PASSWORD_database` | *(from URL: password)* |
   | `SERVERPOD_PASSWORD_serviceSecret` | *(generate a long random string, e.g. 32+ chars)* |
   | `SERVERPOD_APPLY_MIGRATIONS` | `true` *(set to `true` for first deploy only; then remove or set to `false`)* |

   To get `SERVERPOD_DATABASE_*` from the Internal URL:  
   `postgres://USER:PASSWORD@HOST:5432/DATABASE` → Host = `HOST`, User = `USER`, Password = `PASSWORD`, Database = `DATABASE`.

6. (Optional) **Advanced** → add a **Health Check Path** if your Serverpod exposes one (e.g. `/` or an API health route); otherwise leave blank.

7. Click **Create Web Service**. Render will build the Docker image and deploy. First deploy can take several minutes.

## 3. Get your backend URL

When the deploy succeeds, the service URL is:

- **https://neon-nexus-server.onrender.com** (replace with your service name).

Use this in your Flutter app as the server URL for production.

## 4. After first deploy (migrations)

- After the first successful deploy, go to **Environment** and remove `SERVERPOD_APPLY_MIGRATIONS` or set it to `false` so migrations don’t run on every restart.
- Trigger a **Manual Deploy** if you changed env vars.

## 5. Redis (optional)

- Leave Redis **disabled** (default) so you don’t need another service.
- If you need Redis later, you can add a free **Redis** instance on Render and set `SERVERPOD_REDIS_ENABLED`, `SERVERPOD_REDIS_HOST`, `SERVERPOD_REDIS_PORT`, `SERVERPOD_PASSWORD_redis`.

## Render troubleshooting

- **Build fails:** Ensure **Root Directory** is `neon_nexus_server` and the Dockerfile builds (e.g. Dart `/runtime/` path – see main Troubleshooting below).
- **Service won’t start / 503:** Check **Logs** in Render. Ensure the server listens on **0.0.0.0** and port **8080**; Serverpod’s default config does.
- **Database connection refused:** Use the **Internal Database URL** host (not the external one) and ensure the web service and Postgres are in the same region.

---

# Point your Flutter app at the live backend (Fly or Render)

Use your deployed backend URL in the Flutter app:

- **Development:** Keep `http://localhost:8082` (or your local URL) when running the server locally.
- **Production / Test build:** Use your live URL:
  - **Fly:** `https://neon-nexus-server.fly.dev`
  - **Render:** `https://neon-nexus-server.onrender.com`

Where this is set depends on your client (e.g. `assets/config.json` or `getServerUrl()`). Example `config.json` for production:

```json
{
  "serverUrl": "https://neon-nexus-server.onrender.com"
}
```

Then build your Flutter app (e.g. for Android/iOS) and it will talk to the **live** backend.

# Security notes (both Fly and Render)

- **Never commit** `config/passwords.yaml` or put production passwords in the repo (it’s in `.gitignore`).
- Use **new, strong passwords** for production (database, serviceSecret, Redis). The ones in the repo are for local/dev only.
- Rotate any secret if it might have been exposed.

# Making the Flutter app public later

When you’re ready to ship the app:

- **Android:** Build an AAB and publish to Google Play (or distribute the APK).
- **iOS:** Build and submit to App Store (or TestFlight).
- Keep the backend URL in the app pointing at your live URL (e.g. `https://neon-nexus-server.onrender.com` or `https://neon-nexus-server.fly.dev`) or a custom domain.
