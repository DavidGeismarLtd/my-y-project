bundle exec rake db:drop DISABLE_DATABASE_ENVIRONMENT_CHECK=1
bundle exec heroku pg:pull postgresql-cubic-00181 postgres://postgres:password@localhost/ecommmerce_saas_multitenant_development -a yunoo-b2c-pi-moodle-api-zlnyvc
bundle exec rake after_production_db_pull:update_accounts_subdomain
bundle exec rake db:migrate
bundle exec rake after_production_db_pull:update_demo_products
bundle exec rake editables:migrations:add_fields_or_pages
