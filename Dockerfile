ARG RUBY_VERSION=3.3.0
FROM ruby:${RUBY_VERSION}-slim

ENV BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_JOBS=4 \
    BUNDLE_RETRY=3 \
    RAILS_LOG_TO_STDOUT=1 \
    RAILS_SERVE_STATIC_FILES=1

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
      build-essential \
      curl \
      git \
      libpq-dev \
      libyaml-dev \
      pkg-config \
      postgresql-client && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock* ./
RUN gem install bundler -v "2.5.23" && bundle _2.5.23_ install

COPY . .

RUN chmod +x bin/* 2>/dev/null || true

EXPOSE 3000
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
