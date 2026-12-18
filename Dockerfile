FROM node:20.18.1-bookworm-slim

COPY --from=oven/bun:1 /usr/local/bin/bun /usr/local/bin/bun

ENV PNPM_HOME="/pnpm" \
    PATH="/pnpm:$PATH" \
    NEXT_TELEMETRY_DISABLED=1 \
    PUPPETEER_SKIP_DOWNLOAD=true
RUN npm install -g pnpm@10.33.4

WORKDIR /shadcn-ui

COPY pnpm-lock.yaml pnpm-workspace.yaml .npmrc package.json ./
RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
    pnpm fetch --store-dir /pnpm/store

COPY . .
RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
    pnpm install --frozen-lockfile --offline --store-dir /pnpm/store \
    && pnpm approve-builds --all

ARG NEXT_PUBLIC_APP_URL=http://localhost:4000
ARG NEXT_PUBLIC_V0_URL=https://v0.dev
ENV NEXT_PUBLIC_APP_URL=$NEXT_PUBLIC_APP_URL \
    NEXT_PUBLIC_V0_URL=$NEXT_PUBLIC_V0_URL

# ARG BUILD_THREADS=2
ARG BUILD_THREADS=2
ARG STATIC_GENERATION_MAX_CONCURRENCY=1
ENV CPUS=${BUILD_THREADS}
ENV STATIC_GENERATION_MAX_CONCURRENCY=${STATIC_GENERATION_MAX_CONCURRENCY}
ARG TOKIO_WORKER_THREADS=2
ENV TOKIO_WORKER_THREADS=${TOKIO_WORKER_THREADS}
RUN NODE_OPTIONS="--max-old-space-size=4096" pnpm v4:build

ENV NODE_ENV=production
EXPOSE 4000
CMD ["pnpm", "--filter=v4", "start"]
