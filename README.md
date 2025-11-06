# Table of Contents

1.  [Setup](#orgd25b6f9)
    1.  [Installation](#org463100b)
    2.  [Makefile](#org2610b08)
2.  [Managing Databases](#orgd5f04ba)
    1.  [Pull back prod db](#org75da0fb)
    2.  [Pull back staging db](#org73747d8)
3.  [Manage Pipelines](#orgda75bf0)
    1.  [To debug pipelines locally](#orgbed49db)
    2.  [Preview emails](#org5d1a178)
4.  [Stripe](#org697f5ce)
5.  [Other](#orgdb7bd1e)
    1.  [Editable fields](#org29d010b)
    2.  [No verify to deactivate tests](#org5b13b4d)
    3.  [Copy db from yunoo staging](#orgea5bfb6)
    4.  [How to create a new session on 360Learning](#org77b3bb2)
    5.  [How to generate a wildcard certificate using certbot](#org4a61bba)
    6.  [Setup a new customer](#orge2c3e98)
        1.  [List of critical manual tests to perform](#org1860df4)
        2.  [how to add ssl for a new custom domain](#orgf3360d1)
        3.  [creating a new demo<sub>account</sub>](#org11c9d02)


<a id="orgd25b6f9"></a>

# Setup

<a id="org463100b"></a>
## Installation

To be able to run the application, install Docker then clone the repository and run:

`$ make up` Build all containers and init database

Then run the following commands in separate terminal tabs

`$ make dev-server` Starts the rails development server

`$ make sidekiq` Starts Sidekiq for background jobs

`$ make watch-js` Watches JavaScript files and recompiles on changes

`$ make watch-css` Watches CSS files and recompiles on changes

<a id="org9d62a7e"></a>

## Makefile

You can find at the root folder a makefile with a lof of commands

`$ make help`

### Docker environment

Build and run required containers

`$ make up`

Stop containers

`$ make down`

Starts the rails development server

`$ make dev-server`

Starts Sidekiq for background jobs

`$ make sidekiq`

Watches JavaScript files and recompiles on changes

`$ make watch-js`

Watches CSS files and recompiles on changes

`$ make watch-css`

### Bundler

Install Rails dependencies

`$ make install`

### Yarn
Install JS/CSS dependencies

`$ make assets-install`

### Database

Reset databases

`$ make reset-db`

This command drop, create database and run migration and fixtures
```
rails db:create
rails db:migrate
rails db:seed
```

### Translations

Upload source translation files to Crowdin

`$ make update-translations`

Download all translation files from Crowdin

`$ make download-translations`

## Manual setup (without Docker)

If you're setting up locally without Docker, follow these steps:

1. Install Ruby

   ```bash
   rvm install ruby-3.2.0 --with-openssl-dir=/opt/homebrew/opt/openssl@1.1/
   ```

2. Create gemset

   ```bash
   rvm use 3.2.0@monetisation --create
   ```

3. Setup env vars for local, ask a developer to get .env.local file.
To be able to download maglev-pro gem, set `GITHUB_TOKEN`, ask a token to Didier if needed.

4. Install Ruby dependencies

   ```bash
   bundle
   ```

   - If problems with `sassc`, remove and reinstall Command Line Tools (you'll temporarily lose Git):

     ```bash
     sudo rm -rf /Library/Developer/CommandLineTools
     xcode-select --install
     sudo xcode-select -s /Library/Developer/CommandLineTools
     sudo xcodebuild -license accept
     ```

5. Create `ecommmerce_saas_multitenant_development` database.

6. Load schema

   ```bash
   rails db:schema:load
   ```

7. Run migrations

   ```bash
   rails db:migrate
   ```

   - If needed to add pgsql extensions:

     ```bash
     psql -U $SUPERUSER -h localhost -d ecommmerce_saas_multitenant_development -c "CREATE EXTENSION IF NOT EXISTS pg_stat_statements;"
     ```

8. Seed database

   ```bash
   rails db:seed
   ```

9. Install Node.js 18

   ```bash
   nvm install 18
   ```

10. Use Node.js 18

   ```bash
   nvm use 18
   ```

11. Install JS/CSS dependencies

    ```bash
    yarn install
    ```

12. In a terminal, run the webpack dev server

    ```bash
    ./bin/webpack-dev-server
    ```

13. In another terminal, run Tailwind watcher

    ```bash
    bin/rails tailwindcss:watch
    ```

14. Create the Maglev site

    ```bash
    bundle exec rake "maglev:create_yunoo_site[riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise]"
    ```

15. Launch Rails server

    ```bash
    rails s
    ```

    Local URL: http://riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me:3000/fr

# Staging env ?

Staging env  is connected to stripe staging platform account called YUNOO-STAGING
demo staging account is connected to stripe connected-account-staging

# Managing Dependencies ?
- Pessimistic locking with pessimize https://hanamimastery.com/episodes/34-versioning-with-pessimize

# Managing Databases

<a id="org75da0fb"></a>

## Pull back prod db

    heroku pg:pull postgresql-corrugated-51739 postgres://postgres:password@localhost/ecommmerce_saas_multitenant_development -a yunoo-b2c-prod
    rake after_production_db_pull:update_accounts_subdomain
    rake db:migrate
    rake editables:migrations:add_fields_or_pages

    All those tasks can be accomplished with sh ./bin/setup_prod_for_local.sh
<a id="org73747d8"></a>

## Pull back staging db

    heroku pg:pull postgresql-cubed-78730 postgres://postgres:password@localhost/ecommmerce_saas_multitenant_development -a yunoo-b2c-staging

## Copy prod db in staging db
  sh bin/copy_prod_to_staging_and_setup.sh
  heroku pg:copy yunoo-b2c-prod::DATABASE DATABASE -a yunoo-b2c-staging
  heroku run rake staging_server:setup_accounts -a yunoo-b2c-staging
  heroku pg:copy sushi::ORANGE GREEN --app sushi-staging
  This would copy data from the ORANGE database of the sushi app to the GREEN database in sushi-staging.
  This could be used to copy production data into a staging app for testing purposes.
<a id="orgda75bf0"></a>

# Manage Pipelines

<a id="orgbed49db"></a>

## To debug pipelines locally

    heroku ci:debug

<a id="org5d1a178"></a>

## Preview emails

<http://localhost:3000/rails/mailers/>


<a id="org697f5ce"></a>

# Stripe
<https://dashboard.stripe.com/dashboard>
<https://www.loom.com/share/8a138e2aa5174b09b27f1398b59c904e>

-   go on stripe and view test data
-   go on payments and find checkout.session.completed
-   click event details and get event id
-   in your shell stripe events resend evt<sub>id</sub>
-   in other shell stripe listen -f localhost:3000/stripe<sub>webhooks</sub>/events
-   this last command will give you a signing secret (put it in your env var)
-   vcard test data = Code 4242 4242 4242 4242


<a id="orgdb7bd1e"></a>

## Stripe

ALL account are created as LIVE ACCOUNT except
- 360Learning connected standard stripe account for production demo platform which is a test account and is connected to the YUNOO stripe platform account
- yunoo-dev-livemode  which is a test connected standard account connected to YUNOO-STAGING platform stripe account
- All Yunoo accounts on staging are connected to stripe platform account YUNOO-STAGING and they all are linked to the stripe connected account Connected-account-staging
- In development/stagin/preview apps we connect all accounts to the staging platform stripe account and the demo client live stripe staging account

### Subscriptions
https://stripe.com/docs/billing/subscriptions/webhooks#state-changes

Configure the behavior of subscriptions in Stripe here : https://dashboard.stripe.com/settings/billing/automatic

#### Configure in the customer portal the behavior for subscription
1) Allow the user to cancel ?
2) Allow the user to update ?
3) When canceled, should the cancelation act right the way ? or only at the end of the period ?

What is the behavior on Yunoo's side ?
- Yunoo reacts to stripe cancelation events
    - In B2C it will remove access from the resource on the LMS
        - Tests
            - Subscription is created with the right period attributes
            - on Cancel event subscription is deleted
            - on update event subscription is updated (cancel_at attribute should be updated)
    - In B2B
        - it will send an email to the organizaiton manager to remove the users
        - if the users are not removed it will automatically randomly remove them



#### Reminders to prevent failed payments
https://stripe.com/docs/billing/revenue-recovery/customer-emails?locale=en-GB#prevent-failed-payments-emails
Under Prevent failed payments in your Subscriptions and emails settings, you can choose to automatically send your customer an email about upcoming renewals and expiring cards.
For upcoming renewals, you can send your customer an email with an embedded link to update their payment information. Stripe only sends these emails when a customer used a card to pay the invoice and it’s set to collect payment automatically. Stripe sends the email before the current renewal period ends based on the days configured in the Upcoming renewal events section. The renewal date in the email uses the customer’s timezone. If the customer’s timezone isn’t defined, it uses the timezone set in your account settings. Otherwise, it defaults to UTC.

For expiring cards, Stripe sends an email 1 month before your customer’s card on file expires

#### manage failed payments


#### Test clocks
https://stripe.com/docs/billing/testing/test-clocks

#### Customer Portals
https://stripe.com/docs/customer-management#limitations

### Payment methods
Users can manage the payment methods they want to accept from stripe checkout using : https://dashboard.stripe.com/settings/payment_methods

### Checkout Settings
https://dashboard.stripe.com/settings/checkout

# Other

<a id="org29d010b"></a>

## Editable fields

Never wrap them on a p tag ALWAYS use a div

<a id="org5b13b4d"></a>

## No verify to deactivate tests

\`\`\`
&#x2013;no-verify
\`\`\`


<a id="orgea5bfb6"></a>

## Copy db from yunoo staging

    heroku pg:copy yunoo-staging::DATABASE_URL DATABASE_URL -a e-commerce-360-essential-plan


<a id="org77b3bb2"></a>

## How to create a new session on 360Learning

Tableau de bord > session de parcours > selectionner votre session > options avancées


<a id="org4a61bba"></a>

## How to generate a wildcard certificate using certbot

<https://medium.com/@saurabh6790/generate-wildcard-ssl-certificate-using-lets-encrypt-certbot-273e432794d7>

1.

    sudo certbot certonly --manual \
     --preferred-challenges=dns \
     --email davidgeismar@yunoo.io \
     --server https://acme-v02.api.letsencrypt.org/directory \
     --agree-tos \
     --manual-public-ip-logging-ok \
     -d "*.yunoo.io"


<a id="orge2c3e98"></a>

## Setup a new customer

Add custom valid callback url for different providers (facebook, google)

Add a human name

<a id="org1860df4"></a>

### List of critical manual tests to perform

-   Import of programs and sessions are okay
-   I can create a product
-   SSO is ok
-   I can publish a program
-   I can buy a program in any of the modes (session selectable - auto)


<a id="orgf3360d1"></a>

### how to add ssl for a new custom domain

<https://stackoverflow.com/questions/36851571/how-do-you-install-a-letsencrypt-ssl-certificate-on-heroku>


<a id="org11c9d02"></a>

### creating a new demo<sub>account</sub>

#### creating the account with the subdomain and the account owner email
heroku run bundle exec rake accounts:create_account\["orangecyberdefense","davidgeismar+orangecyberdefense@yunoo.io","fr","EUR","three_sixty_learning","true"\] -a yunoo-b2c-prod

- update to auto_sync true

- buy ssl for custom domain

- add ssl on heroku

- update domain subdomain

- update on mailgun for email delivery

- update stripe tax

rake accounts:create_demo_account\["riseup-demo","davidgeismar+riseup-demo@yunoo.io","fr","rise_up", "true"\] -a yunoo-b2c-staging
#### associate stripe staging account on staging
heroku run bundle exec rake staging_server:associate_stripe_staging_account\["greta-cdma"\] -a yunoo-b2c-staging

### adding languages to an account
rake accounts:add_languages\["en","edunao"\]

### adding currencies to an account
rake accounts:add_currencies\['USD GBP','demo'\]

### create demo accounts
rake accounts:create_demo_accounts\["centre-inffo"\]
### Generating a new yml file in a new locale
bundle exec rake translations:create_translation_file\["pl"\]
where pl is the target language

#### adding the redirect uri for facebook and google

##### Google

- go to https://console.cloud.google.com/apis/credentials?pli=1&authuser=1&project=yunoo-320312
- Click Yunoo Prod (https://console.cloud.google.com/apis/credentials/oauthclient/292963385631-14dmqtncj5n4iged9vu2r1afediegurq.apps.googleusercontent.com?authuser=1&project=yunoo-320312)
- click edit in OAuth 2.0 Client IDs section Yunoo prod project
- In Authorized redirect URIs add https://subdomain.yunoo.io/auth/google_oauth2/callback
- if you are testing locally use https://console.cloud.google.com/apis/credentials?project=yunoo-test&authuser=1

##### Facebook
- go to https://developers.facebook.com/apps/541923246948480/fb-login/settings/
- In Valid OAuth Redirect URIs add https://subdomain.yunoo.io/auth/facebook/callback
### Generating Sitemaps
Using ```rake sitemap:refresh``` will notify Google and Bing to let them know that a new sitemap is available.
To generate new sitemaps without notifying search engines, use ```rake sitemap:refresh:no_ping```

### All translation fields

Argument - description
Author - Bio + headline
CoursesProgram - preview_video_url, yunoo_title
EditableField - value
Program  - description, goals, headline, yunoo_title
Skill - yunoo_name

All those fields can have translations if the transaction doesnt exist for a specific language, they fallback on the website default locale (GlobalConfigs).


### Reset test user stripe id

When Account goes live, reset test user stripe id.

### ONBOARDING VIDEOS

## Publish a Program in session mode unique
https://www.loom.com/share/5e680cab636649b2b57490181736d03c

## Publish a Program with session selectable mode
https://www.loom.com/share/616ce4297e374debb08a072da125e9fc

### Customer journeys (buy now, select session, add_to_cart)
https://www.loom.com/share/a60f663621b847faa792fe31875b9ad2

## Backups
```heroku pg:backups:schedule DATABASE_URL --at '02:00 Europe/Paris' --app yunoo-b2b-prod
```

Scheduling automatic daily backups of postgresql-corrugated-51739 at 02:00 Europe/Paris... done

## Maglev
- bundle exec rails maglev:vite:install_dependencies
- bundle exec rails maglev:vite:build_all

## Upgrade

heroku maintenance:on -a yunoo-b2b-prod
heroku pg:copy DATABASE_URL HEROKU_POSTGRESQL_NAVY --app yunoo-b2b-prod
heroku pg:promote HEROKU_POSTGRESQL_NAVY --app yunoo-b2b-prod
heroku maintenance:off --app yunoo-b2b-prod
heroku addons:destroy postgresql-elliptical-05144 --app yunoo-b2b-prod

## Pushing to staging from terminal using heroku cli

git push staging staging:master


## Adding enterprise features to an account

bundle exec rake app_options:add_enterprise_features\["cmacgm"\]

# COMMISSIONS

- Commissions are calculated based on the subtotal of the basket ```price_without_tax``` of items
- application_fee is calculated before user has opportunity to enter promotion code
- If promo code is used during checkout we perform a partial refund of the application fee based on the actual subtotal of basket

# STRIPE CHECKOUT SESSION
- stripe_checkout_session["amount_total"] includes discount and tax
- stripe_checkout_session["amount_subtotal"] doesnt include discount

# SPEC
## Run it in //
PARALLEL_TEST_PROCESSORS=4 rake parallel:spec
## Get a single output
PARALLEL_TEST_PROCESSORS=4 rake parallel:spec -- --serialize-stdout --serialize-stderr

# CACHE
## Usage
- Use the singleton available at ::Cache::Service.instance
- The service is comprised of 2 main methods
    - build_cache_key which takes as argument the tenant (account) id and an array of strings to build the cache key. Every cache keys generated by this method is prefixed by the "#{tenant_id}__"
    - fetch which takes as argument the key, a hash option and a block in order to store the value if does not exist.

- The service provide 3 more methods
    - clear (to clear the whole cache)
    - drop_key (to clear a specific cache key)
    - cached_keys which return an array of all the manualy added cache entries (for development or debug purposes)

## Cache clear in prod

- Rails.cache.redis.flushdb
## Cache debug
You can see what keys are stored in the redis cache using :

- Get all the keys Rails.cache.redis.keys
- Get keys that match pattern Rails.cache.redis("prefix*")
-
-   ::Cache::Service.instance.cached_keys (manual entries only, not counting the `cache` view helper which is managed by Rails)
- With redis-cli :
    ```
    ➜ redis-cli
    127.0.0.1:6379> KEYS *
    1) "yunoo_cache_keys"
    ```

    - If you want to query the cache entries for a specific tenant
    ```
    127.0.0.1:6379> KEYS 56__*
    1) "56__en__skills"
    2) "56__en__page__catalogue"
    3) "56__en__filter_product__da39a3ee5e6b4b0d3255bfef95601890afd80709"
    4) "56__en__global_editables"
    5) "56__en__categories"
    6) "56__en__available_languages"
    7) "56__en__accepted_locales"
    8) "56__en__page__catalogue__editable_fields"
    9) "56__en__languages"
    10) "56__en__available_languages_count"
    11) "56__fr__available_languages_count"
    ```

## Cache spec debug
- upgrade Chromedriver
```
brew upgrade chromeDriver
```
- fix macOS authorization for executable chromedriver
```
xattr -d com.apple.quarantine $(which chromedriver)
```


# HISTORY
## Merge commits over squash commits
https://betterprogramming.pub/why-i-prefer-regular-merge-commits-over-squash-commits-cadd22cff02c
## Use conventional commits
Conventional commits are a structured way to write commit messages that make it easier to automatically generate a changelog, understand the history of a project, and improve the automation of various tasks. These commits follow a specific syntax and structure, which allows tools to understand the purpose of each commit and classify it accordingly.

The structure of a conventional commit is as follows:

Copy code
<type>[optional scope]: <description>

[optional body]

[optional footer]
The type field is used to describe the purpose of the commit. Some common types include:

feat: a new feature
fix: a bug fix
docs: documentation changes
style: changes that do not affect the meaning of the code (such as formatting or whitespace changes)
refactor: changes that neither fix a bug nor add a new feature
perf: changes that improve performance
test: adding or updating tests
The optional scope field is used to specify the part of the codebase that the commit affects. For example, you might use scope to specify a module, a file, or a specific function.

The description field is a brief summary of the changes made in the commit. It should be written in imperative tense (e.g., "Fix bug" rather than "Fixed bug" or "Fixes bug") and should not end in a period.

The optional body field is used to provide more detailed information about the commit. It should be separated from the description by a blank line and should be used to explain the motivation for the change and the approach taken to implement it.

The optional footer field is used to reference related issues or pull requests. For example, you might use footer to say "Fixes #123" to indicate that the commit resolves issue number 123.

Conventional commits can be used with a variety of tools, such as commitlint and conventional-changelog, to automatically generate changelogs, automate version bumps, and more. They can also be useful for teams that want to establish a consistent style for writing commit messages and for projects that want to make it easier for contributors to understand the project's history and contribute to it.

# Modals
## Normal Modals
- callback_modal
- cpf_modal
- add_collaborator_modal
- add_collaborators_modal
- select_quantity_modal (number of learners)

## Remote Modals
- sessions_modal
- enroll_collaborators_modal
- enroll_collaborator_modal
- registrations_for_learning_item
- registrations_for_user

# Features

## Prefill with data from LMS
### Description
Upon selection of a lms_learning_item in the product dashboard, we give the user the option to prefill the product form with data from the LMS.
For this we operate a mapping between the LMS attributes and our own.
The mappings are described in `LearningManagementSystems::{LmsName}::DataMappings`class.

### 360Learning
#### Demo
##### EN
https://www.loom.com/share/c07ab63785dc41bf87dec377b5654d64

##### FR
https://www.loom.com/share/c6b01fe7c09345ac8c27149716ffbba5?focus_title=1&muted=1&from_recorder=1


#### Group

##### Prefilled attributes
    - Name from LMS which fills the Yunoo title

#### Path
    - **title** from LMS which fills **Yunoo title**
    - **description** from LMS which fills **Description**
    - **skillIds** from LMS which fills **Skills**
    - **translationsLangs** from LMS fills **available_languages**

#### Program
    - **name** from LMS which fills **Yunoo title**
    - **description** from LMS which fills **Description**
    - **skills** from LMS which fills **Skills**
    - **author** from LMS fills **author**

### RiseUp

#### Group

#### Training
    - **title** from LMS which fills **Yunoo title**
    - **description** from LMS which fills **Description**
    - **skills** from LMS which fills **Skills**
    - **eduration** from LMS fills **duration_in_minutes**
    - **categories** from LMS fills **category_ids**

## Access Control List

### Generator
There is a generator to add new Acls
TODO there should be one to remove them too
You can only add one model at a time or validations will go crazy.
One acl added = 1 deployment

### Demo
#### FR
https://www.loom.com/share/b02e08006d3d42eb86c7b08d104ae5da


#### EN
https://www.loom.com/share/7e3494c56e60465ca8235f766ea94ca3
## AccountOwner
They have access to everything within their account

## Managers
Their Access is controlled via the access_control_list jsonb field

## Customers
No impact

## Collaborators
No impact

## Moodle functions

core_course_create_courses
core_course_get_categories
core_course_get_contents
core_course_get_courses
core_enrol_get_enrolled_users
core_group_add_group_members
core_group_get_groups
core_user_create_users
core_user_get_users
enrol_manual_enrol_users

<!-- if moodle workplace -->
tool_tenant_get_tenants
tool_tenant_suspend_users
tool_tenant_unsuspend_users
tool_tenant_delete_users
tool_tenant_allocate_users
<!-- if competencies activated -->
core_competency_list_course_competencies


# chromedriver

brew install --cask chromedriver # Mac

