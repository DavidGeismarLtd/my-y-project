# README
# INSTALL
## yarn
- install node < v15
- yarn install --check-files
## Setup on your locale machine

- Install the gems using `bundle install`.
- Ask for .env file, create a .env.local, .env.test
- Install yarn packages using `yarn install --check-files`
- Setup the database with `rake db:create db:setup`.
- For editable files, run the command `bundle exec rake editables:migrations:add_fields_or_pages`

PS: If you run into an error with Puma, this might save your butt
```
bundle config build.puma --with-cflags="-Wno-error=implicit-function-declaration"
```

PS: If you run into an error with PG, this might save your butt
```
brew install libpq
bundle config build.pg --with-opt-dir="/usr/local/opt/libpq"
```

## Edit .env.local from .sample.env
//TODO make a .sample.env (then migrate env variables to SSM or other services like that)

# DATABASE + SEED

```
bundle exec rake db:create
bundle exec rake db:migrate
bundle exec rake db:seed
```





# MANAGING DATABASES 
## pull back prod db

```
heroku pg:pull postgresql-corrugated-04858 ecommmerce_saas_multitenant_development -a e-commerce-360-multitenant
```

## pull back staging db

```
heroku pg:pull postgresql-spherical-20492 ecommmerce_saas_multitenant_development -a e-commerce-360-staging
```


# MANAGING PIPELINES
# To debug pipelines locally

```
heroku ci:debug
```

# MANAGING EMAILS
## Preview emails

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

```
--no-verify
```

# copy db from yunoo staging

```
heroku pg:copy yunoo-staging::DATABASE_URL DATABASE_URL -a e-commerce-360-essential-plan
```

#How to create a new session on 360Learning

Tableau de bord > session de parcours > selectionner votre session > options avancées

#How to generate a wildcard certificate using certbot
https://medium.com/@saurabh6790/generate-wildcard-ssl-certificate-using-lets-encrypt-certbot-273e432794d7
1.

```
sudo certbot certonly --manual \
 --preferred-challenges=dns \
 --email davidgeismar@yunoo.io \
 --server https://acme-v02.api.letsencrypt.org/directory \
 --agree-tos \
 --manual-public-ip-logging-ok \
 -d "*.yunoo.io"
```

# Setup a new customer

Add custom valid callback url for different providers (facebook, google)
#List of critical manual tests to perform

- Import of programs and sessions are okay
- I can create a product
- SSO is ok
- I can publish a program
- I can buy a program in any of the modes (session selectable - auto)
# how to add ssl for a new custom domain
https://stackoverflow.com/questions/36851571/how-do-you-install-a-letsencrypt-ssl-certificate-on-heroku

# creating a new demo_account

bundle exec rake accounts:create_demo_account\["boutique"\]
