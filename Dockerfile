# syntax=docker/dockerfile:1

FROM ruby:3.3.10-bookworm AS base

RUN apt-get update -qq \
  && apt-get install --no-install-recommends -y \
    build-essential \
    curl \
    git \
    libpq-dev \
    libyaml-dev \
    pkg-config \
  && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
  && apt-get install --no-install-recommends -y nodejs \
  && corepack enable \
  && corepack prepare yarn@1.22.22 --activate \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Railway injects PORT at runtime (often 8080). Keep EXPOSE aligned so the
# public domain target port matches what Puma binds.
ENV RAILS_ENV=production \
    RACK_ENV=production \
    NODE_ENV=production \
    RAILS_SERVE_STATIC_FILES=true \
    RAILS_LOG_TO_STDOUT=true \
    PORT=8080 \
    BUNDLE_DEPLOYMENT=1 \
    BUNDLE_WITHOUT="development:test"

COPY Gemfile Gemfile.lock ./
RUN bundle install \
  && rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

COPY . .

RUN mkdir -p tmp/pids tmp/cache tmp/sockets log storage \
  && chmod +x bin/docker-entrypoint

# Dummy key is only for build-time asset compilation; Railway injects the real
# SECRET_KEY_BASE / DATABASE_URL at runtime.
RUN SECRET_KEY_BASE=precompile_placeholder \
    DATABASE_URL=postgres://postgres:postgres@127.0.0.1:5432/splitwise_production \
    NODE_OPTIONS=--openssl-legacy-provider \
    bundle exec rake assets:precompile \
  && yarn cache clean

EXPOSE 8080

ENTRYPOINT ["bin/docker-entrypoint"]
