e# README
# Setup on your locale machine

`bundle install`
if you run into an error with Puma, this might save your butt
`bundle config build.puma --with-cflags="-Wno-error=implicit-function-declaration"
Ask for .env file, create a .env.local, .env.test
`yarn install --check-files`
`rails db:create db:migrate`
`rails db:seed` -> creates an amin for your app
`bundle exec rake editables:migrations:add_fields_or_pages`-> for your editables

# pull back prod db

heroku pg:pull postgresql-amorphous-65042 premium_plan_with_site_development -a e-commerce-360-premium-plan

# To debug pipelines locally

heroku ci:debug

# Preview emails

http://localhost:3000/rails/mailers/


# STRIPE
https://dashboard.stripe.com/dashboard
https://www.loom.com/share/8a138e2aa5174b09b27f1398b59c904e
- go on stripe and view test data
- go on payments and find checkout.session.completed
- click event details and get event id
- in your shell stripe events resend evt_id
- in other shell stripe listen -f localhost:3000/stripe_webhooks/events
- this last command will give you a signing secret (put it in your env var)

# editable fields

Never wrap them on a p tag ALWAYS use a div

# no verify to deactivate tests
--no-verify

# copy db from ecommerce-premium staging

heroku pg:copy ecommerce-premium-staging::DATABASE_URL DATABASE_URL -a e-commerce-360-essential-plan

#How to create a new session on 360Learning

Tableau de bord > session de parcours > selectionner votre session > options avancées
