# Deploying Threadit

## Vercel

The [demo](https://threadit-zeta.vercel.app) uses the repository root and [vercel.json](../vercel.json). Vercel builds the Vite client and routes API, Swagger and Socket.IO requests to the Express service.

Set `MONGODB_URI` to a replica set URI and `CLIENT_URL` to the public origin. Generate separate random values of at least 32 characters for `JWT_SECRET` and `JWT_REFRESH_SECRET`. Keep them in the hosting environment. See [.env.example](../.env.example) for optional providers.

After deployment, check that `/api/health` reports `dbState` as `connected` and `/api/posts/feed` returns JSON.

## Single Render Web Service (`render.yaml`)
In production (`NODE_ENV=production`), Express serves REST `/api/*`, Swagger `/api-docs`, GridFS `/api/media/:fileId`, Socket.IO `/socket.io/*`, and the compiled Vite SPA from `client/dist`.

1. **Create a MongoDB Atlas M0 cluster** (all Atlas clusters run as replica sets, enabling ACID transactions). Copy your SRV connection string.
2. *(Optional)* Seed demo data once:
   ```powershell
   $env:MONGODB_URI="mongodb+srv://<user>:<pass>@<cluster>.mongodb.net/reddit_clone?retryWrites=true&w=majority"
   npm.cmd run seed
   ```
3. Push to GitHub (`.env` is gitignored). In Render, choose **New -> Blueprint** and select this repo.
4. `render.yaml` automatically configures:
   - **Build Command**: `npm run build`
   - **Start Command**: `npm start` (binds to Render's injected `PORT` dynamically — no hardcoded `PORT`!)
   - **Health Check Path**: `/api/health`
   - Auto-generated `JWT_SECRET` and `JWT_REFRESH_SECRET` (both >= 32 chars; production server fails fast if weaker).
5. Fill in the `sync: false` environment variables:
   - `MONGODB_URI`: MongoDB Atlas SRV string
   - `CLIENT_URL`: Your Render URL, e.g. `https://anti-reddit-clone.onrender.com` (no trailing slash)
   - `AI_PROVIDER`: `gemini` or `openai` (if key is omitted, AI automatically degrades to the **local extractive fallback**!)
   - `GEMINI_API_KEY` / `OPENAI_API_KEY`: Optional provider keys
   - `CROSS_SITE_COOKIES`: `false` (same-origin Render setup)

---

## Local MongoDB 7 Replica Set (`docker-compose.yml`)
Start a local MongoDB replica set (`rs0`) with automatic initialization for local development and ACID transaction testing:
```powershell
docker compose up -d
```
Then set in `.env`:
```env
MONGODB_URI=mongodb://localhost:27017/reddit_clone?replicaSet=rs0
JWT_SECRET=replace-with-a-random-string-at-least-32-chars-long
JWT_REFRESH_SECRET=replace-with-a-different-random-string-32-chars-long
```
Run `npm.cmd run seed` and `npm.cmd run dev`.

---

## Post-Deployment Verification Checklist
- `GET /api/health` -> `200` with `"dbState": "connected"`
- `GET /api-docs` -> Interactive OpenAPI 3.0.3 Swagger UI
- Login as `demo_user` / `Password123!` sets an `HttpOnly` `refreshToken` cookie (no JWT in `localStorage`!)
- AI Post Summary, Thread Digest, and Mod-Assist work online (Gemini/OpenAI) and offline (Local Extractive Fallback)
- GridFS images load from `/api/media/:fileId` with `nosniff` + sandbox CSP
- Live 1:1 Chat, Group Chat (`/chat`), and Bell Notifications sync over WebSocket (`wss://`)
- Deep link refresh on `/r/programming`, `/r/memes/mod`, `/chat`, and `/u/demo_user` serves the SPA (no 404)
