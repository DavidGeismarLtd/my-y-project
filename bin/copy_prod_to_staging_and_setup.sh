heroku pg:copy yunoo-b2c-prod::DATABASE DATABASE -a yunoo-b2c-staging
heroku run rake staging_server:setup_accounts -a yunoo-b2c-staging
