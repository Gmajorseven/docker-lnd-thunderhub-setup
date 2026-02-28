FROM node:20-alpine

ARG THUNDERHUB_VERSION=v0.13.31

# Install dependencies
RUN apk add --no-cache \
    git \
    curl \
    ca-certificates

# Create thunderhub user
RUN addgroup -g 1002 thunderhub \
    && adduser -u 1002 -G thunderhub -s /bin/sh -D thunderhub

WORKDIR /app

# Clone and build ThunderHub
RUN git clone --depth 1 --branch ${THUNDERHUB_VERSION} \
    https://github.com/apotdevin/thunderhub.git /app \
    && chown -R thunderhub:thunderhub /app

USER thunderhub

# Install dependencies and build
RUN yarn install --frozen-lockfile \
    && yarn build \
    && yarn cache clean

# ThunderHub web UI
EXPOSE 3000

COPY --chown=thunderhub:thunderhub config/thubConfig.yaml /app/thubConfig.yaml

ENV ACCOUNT_CONFIG_PATH=/app/thubConfig.yaml
ENV NODE_ENV=production

CMD ["yarn", "start"]
