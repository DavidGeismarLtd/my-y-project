bundle exec rake db:drop DISABLE_DATABASE_ENVIRONMENT_CHECK=1
bundle exec heroku pg:pull postgresql-cubic-00181 postgres://uebnwgmuwtmmxi:9c6741fe50ac9fba9208cf28b79f3efcf19a97e321feace0eb432ac550fe23d8@ec2-52-50-171-4.eu-west-1.compute.amazonaws.com:5432/d7da5b45vik8an -a yunoo-b2c-pi-moodle-api-zlnyvc
bundle exec rake after_production_db_pull:update_accounts_subdomain
bundle exec rake db:migrate
bundle exec rake after_production_db_pull:update_demo_products
bundle exec rake editables:migrations:add_fields_or_pages
