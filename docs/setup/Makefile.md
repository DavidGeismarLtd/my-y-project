# Makefile

Many projects have some custom scripts: a wrapper to run unit or integration tests, a script that runs the PHP built-in server, and more. Scripts for which writing a Symfony console command would not make sense.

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

### Composer

Install Symfony and PHP dependencies

`$ make install`

### Yarn

To manage assets the project uses [Webpack Encore](https://symfony.com/doc/current/frontend.html)

Install JS/CSS dependencies

`$ make assets-install`

Build assets

`$ make assets-dev`

Install legacy JS/CSS dependencies

`$ make assets-legacy-install`

Build legacy assets

`$ make assets-legacy-dev`

```
# To compile assets automatically on change
$ make assets-watch

# To compile assets on development mode
$ make assets-dev

# To compile assets production mode
$ make assets-build

# To compile legacy assets automatically on change
$ make assets-legacy-watch

# To compile legacy assets on development mode
$ make assets-legacy-dev

# To compile legacy assets production mode
$ make assets-legacy-build
```


### Database

Reset databases

`$ make reset-db`

This command drop, create database and run migration and fixtures
```
php bin/console doctrine:database:drop --force || true
php bin/console doctrine:database:create
php bin/console doctrine:migrations:migrate -n
php bin/console doctrine:fixtures:load --append
```

### Application

Run all the instalation scripts
`make coffee`

Run all the instalation scripts and reset database
`make coffee-cookie`

### Translations

Enable GIT pre-commit hook to run PHP-cs-fixer and ESLint on staged files

`$ make enable-pre-commit`
