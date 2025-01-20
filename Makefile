#!make

# Misc
.DEFAULT_GOAL = help
.PHONY        =  # Not needed here, but you can put your all your targets to be sure
                 # there is no name conflict between your files and your targets.

upload-translations: ## Upload translation source files configuration files
	@label=$(label)
ifndef label
	@echo "ERROR: A label is mandatory.\nUsage: \033[1;34mmake\033[0m \033[1;36mupload-translations\033[0m \033[1;33mlabel=my_feature_flag\033[0m"
	@exit 61
endif
	crowdin upload sources --branch "[riseup-yunoo] master" --label=$(label)

download-translations: ## Download translation files
	crowdin download --branch "[riseup-yunoo] master"

help: ## Outputs this help screen
	@grep -E '(^[a-zA-Z0-9_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | \
	grep -v "start-storybook-sync" | \
	awk 'BEGIN {FS = ":.*?## "}{printf "\033[32m%-30s\033[0m %s\n", $$1, $$2}' | \
	sed -e 's/\[32m##/[33m/'
