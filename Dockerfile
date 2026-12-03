
# BUILD STAGE
FROM node:22-alpine AS builder

WORKDIR /app

RUN corepack enable

COPY package.json pnpm-lock.yaml ./

# Activate the project's pnpm version
RUN corepack install

# Install dependencies
RUN pnpm install --frozen-lockfile

COPY . .

# Build Nuxt
RUN pnpm build


# PRODUCTION STAGE
FROM node:22-alpine AS production

WORKDIR /app

ENV NODE_ENV=production
ENV NITRO_HOST=0.0.0.0
ENV NITRO_PORT=3000

COPY --from=builder /app/.output ./.output

USER node

EXPOSE 3000

CMD ["node", ".output/server/index.mjs"]
