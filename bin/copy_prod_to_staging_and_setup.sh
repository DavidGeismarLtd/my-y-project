heroku pg:copy yunoo-b2c-prod::DATABASE DATABASE -a yunoo-b2c-staging
heroku run rake db:migrate -a yunoo-b2c-staging
heroku run rake staging_server:setup_accounts -a yunoo-b2c-staging
heroku run rake staging_server:reset_stripe_products -a yunoo-b2c-staging
