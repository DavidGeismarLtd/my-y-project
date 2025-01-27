# Makefile

You can find at the root folder a makefile with a lof of commands
`$ make help`

## Useful commands

### Docker environment

Build and run required containers
`$ make up`

Stop containers
`$ make down`

Rebuild containers in case of changes in a Dockerfile - generally announced in #dev or #dev-announcement
`$ make rebuild`

Starts the rails development server
`$ make dev-server`

Starts Sidekiq for background jobs
`$ make sidekiq`

Watches JavaScript files and recompiles on changes
`$ make watch-js`

Watches CSS files and recompiles on changes
`$ make watch-css`

### Bundler

Install Rails dependencies
`$ make install`

### Yarn
To manage assets the project uses [Webpack Encore](https://symfony.com/doc/current/frontend.html)

Install JS/CSS dependencies
`$ make assets-install`

Build assets
`$ make assets-dev`

Install legacy JS/CSS dependencies
`$ make assets-legacy-install`

### Database

Reset databases
`$ make reset-db`

This command drop, create database and run migration and fixtures
```
rails db:create
rails db:migrate
rails db:seed
```

### Translations

Upload source translation files to Crowdin
`$ make update-translations`

Download all translation files from Crowdin
`$ make download-translations`

