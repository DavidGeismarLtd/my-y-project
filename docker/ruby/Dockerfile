FROM ruby:3.2.0

# Set environment variables
ENV BUNDLER_VERSION=2.4.21 \
    RAILS_VERSION=7.0.8.6 \
    NODE_VERSION=16.20.2 \
    NPM_VERSION=8.19.4

# Install required system dependencies
RUN apt-get update -qq && apt-get install -y \
    build-essential \
    libpq-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install specific Node.js version
RUN curl -fsSL https://deb.nodesource.com/setup_16.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g npm@$NPM_VERSION && \
    node -v && npm -v

# Install Yarn
RUN npm install -g yarn

# Install the latest Bundler and Rails versions
RUN gem update --system && \
    gem install bundler -v $BUNDLER_VERSION && \
    gem install rails -v $RAILS_VERSION

# Github token
ENV GITHUB_TOKEN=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
ENV BUNDLE_PATH=/app/vendor/bundle

# Set the working directory
WORKDIR /app

# Keep container alive for debug
CMD ["tail", "-f", "/dev/null"]
