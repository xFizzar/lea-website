
# ===================================
# BUILD STAGE
# ===================================
FROM node:22-alpine AS builder

WORKDIR /app

# Enable pnpm through Corepack
RUN corepack enable

# Copy dependency files
COPY package.json pnpm-lock.yaml ./

# Install dependencies
RUN pnpm install --frozen-lockfile

# Copy application source
COPY . .

# Build Nuxt application
RUN pnpm build


# ===================================
# PRODUCTION STAGE
# ===================================
FROM node:22-alpine AS production

WORKDIR /app

ENV NODE_ENV=production
ENV NITRO_HOST=0.0.0.0
ENV NITRO_PORT=3000

# Copy Nuxt production output
COPY --from=builder /app/.output ./.output

# Run as non-root user
USER node

EXPOSE 3000

CMD ["node", ".output/server/index.mjs"]
