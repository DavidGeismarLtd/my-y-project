#!make

# Executables: local only
DOCKER = docker
DOCKER_COMP = docker compose

WORKDIR = /app
RUBY_IMAGE = riseup-monetisation-ruby
DOCKER_EXEC_RUBY = docker exec -it ${RUBY_IMAGE}
DOCKER_EXEC_RUBY_NO_INTERACTIVE = docker exec ${RUBY_IMAGE}
NODE_IMAGE_18 = node:18.20.6
DOCKER_EXEC_NODE_18 = docker run --rm -v .:${WORKDIR} -w ${WORKDIR} ${NODE_IMAGE_18}

# Misc
.DEFAULT_GOAL = help
.PHONY        =  # Not needed here, but you can put your all your targets to be sure
                 # there is no name conflict between your files and your targets.

##—— Docker 🐳 ————————————————————————————————————————————————————————————————
up: ## Start the Docker containers
	@$(DOCKER_COMP) -f docker/common.yml -p riseup-monetisation down || true
	@$(DOCKER_COMP) -f docker/common.yml -p riseup-monetisation up -d --build
	@test -d vendor/bundle || (make install && make assets-install && make reset-db)
	@echo "✅ Everything is set up successfully! You can now run the following commands in separate terminal tabs:"
	@echo "➡️  make dev-server   # Starts the rails development server"
	@echo "➡️  make sidekiq      # Starts Sidekiq for background jobs"
	@echo "➡️  make watch-js     # Watches JavaScript files and recompiles on changes"
	@echo "➡️  make watch-css    # Watches CSS files and recompiles on changes"
	@echo "🌎 Web is now reachable at http://riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me:3000/fr"

down: ## Stop the Docker containers
	@$(DOCKER_COMP) -f docker/common.yml -p riseup-monetisation down

bash: ## Enter in container Ruby
	@$(DOCKER_EXEC_RUBY) /bin/bash

install: assets-install ruby-install

dev-cli:
	@$(DOCKER_EXEC_RUBY) rails c

dev-server:
	@$(DOCKER_EXEC_RUBY) rails s -b 0.0.0.0

watch-js:
	@$(DOCKER_EXEC_RUBY) ./bin/webpack-dev-server

watch-css:
	@$(DOCKER_EXEC_RUBY) rails tailwindcss:watch

sidekiq:
	@$(DOCKER_EXEC_RUBY) bundle exec sidekiq

##—— Ruby 💎 ——————————————————————————————————————————————————————————————————
ruby-install: ## Build ruby dependencies using bundler
	@$(DOCKER_EXEC_RUBY) bundle install

lint: ## Run lint-staged
	@$(DOCKER_EXEC_RUBY_NO_INTERACTIVE) bundle exec rubocop -a --fail-level E

lint-commit: ## Run commitlint
	@$(DOCKER_EXEC_RUBY_NO_INTERACTIVE) bash -c 'npm run lint-commit'

##—— JavaScript 🐱 ————————————————————————————————————————————————————————————
assets-install: ## Build javascript dependencies
	@$(DOCKER_EXEC_NODE_18) bash -c 'yarn cache clean -all ; yarn install --check-files'

##—— Database / Redis 🗄  ——————————————————————————————————————————————————————
reset-db: ## Reset database
	@$(DOCKER_EXEC_RUBY) rails db:create
	@$(DOCKER_EXEC_RUBY) rails db:migrate
	@$(DOCKER_EXEC_RUBY) rails db:seed

##—— Translations 🌎 ——————————————————————————————————————————————————————————
upload-translations: ## Upload translation source files configuration files
	@label=$(label)
ifndef label
	@echo "ERROR: A label is mandatory.\nUsage: \033[1;34mmake\033[0m \033[1;36mupload-translations\033[0m \033[1;33mlabel=my_feature_flag\033[0m"
	@exit 61
endif
	crowdin upload sources --branch "[riseup-yunoo] master" --label=$(label)

download-translations: ## Download translation files
	crowdin download --branch "[riseup-yunoo] master"

##—— Git 💾 ———————————————————————————————————————————————————————————————————
help: ## Outputs this help screen
	@grep -E '(^[a-zA-Z0-9_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | \
	grep -v "start-storybook-sync" | \
	awk 'BEGIN {FS = ":.*?## "}{printf "\033[32m%-30s\033[0m %s\n", $$1, $$2}' | \
	sed -e 's/\[32m##/[33m/'

# ngrok:
#	docker run --net=host -it -e NGROK_AUTHTOKEN=XXX ngrok/ngrok:latest http 8000 --domain=X
