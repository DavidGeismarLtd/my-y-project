# syntax=docker/dockerfile:1
FROM ruby:2.7.3-alpine3.13
RUN apk add --update-cache \
    git \
    bash \
    nodejs=14.18.1-r0 \
    nodejs-npm=14.18.1-r0 \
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
COPY Gemfile /yunoo/Gemfile
COPY Gemfile.lock /yunoo/Gemfile.lock
RUN bundle install --jobs 5 --path=/bundle/vendor
COPY . .
RUN bundle install --jobs 5 --path=/bundle/vendor
RUN yarn install --check-files
# Add a script to be executed every time the container starts.
COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]
EXPOSE 3000
