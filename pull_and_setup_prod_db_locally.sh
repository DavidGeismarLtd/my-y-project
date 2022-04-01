bundle exec heroku pg:pull postgresql-corrugated-51739 postgres://postgres:password@localhost/ecommmerce_saas_multitenant_development -a yunoo-b2c-prod
bundle exec rake db:migrate
bundle exec rake after_production_db_pull:update_accounts_subdomain
