# syntax=docker/dockerfile:1
FROM ruby:2.7.3-alpine3.13
RUN apk add --no-cache --update-cache \
    git \
    bash \
    nodejs \
    nodejs-npm \
    build-base \
    postgresql-client \
    postgresql-dev \
    zlib-dev \
    libxml2-dev \
    libxslt-dev \
    readline-dev \
    tzdata
RUN npm i -g npm && \
    npm i -g yarn
WORKDIR /yunoo
COPY Gemfile .
COPY Gemfile.lock .
RUN gem install bundler -v $(cat Gemfile.lock | grep -A1 "BUNDLED WITH" | tail -n 1 | xargs)
RUN bundle config --local path /bundle/vendor
RUN bundle install --jobs 5
COPY package.json .
COPY yarn.lock .
RUN yarn install --check-files
COPY . .
RUN bundle install --jobs 5
# Add a script to be executed every time the container starts.
COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]
EXPOSE 3000
