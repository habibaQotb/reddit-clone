# ---------- Stage 1: build the React client ----------
FROM node:22-alpine AS client
WORKDIR /app/client
COPY client/package*.json ./
RUN npm ci --legacy-peer-deps
COPY client/ ./
RUN npm run build

# ---------- Stage 2: the Express server (final image) ----------
FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app/server

# Copy the package files first so Docker can cache the install step
COPY server/package*.json ./
RUN npm ci --omit=dev --legacy-peer-deps

COPY server/ ./
# In production Express also serves the built client from ../client/dist
COPY --from=client /app/client/dist /app/client/dist

USER node
EXPOSE 5000
CMD ["node", "src/index.js"]
