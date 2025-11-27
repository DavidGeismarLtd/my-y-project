## Database Objects Mapping

This document summarizes the database objects, their purpose, and key relationships, based on the current `db/schema.rb`.

Note: Column comments are included when present. For full column details, see `db/schema.rb`.

### Core tenancy and users

- **accounts**: Tenants/customer workspaces. Central root for most entities.
- **users**: Platform users scoped to an account; supports Devise and invitations.
  - Key columns: `account_id`, `email`, `username`, `type` (STI, e.g., `Customer`, `Collaborator`, `Manager`), `organization_id`, `lms_id`, `preferred_language`.
  - Indexes: unique constraints per account on email/username.
- **roles** / **user_roles**: Simple role system assigning roles to users.
- **accounts_languages** / **languages**: Available languages per account and master list of languages.
- **accounts_currencies** / **currencies**: Enabled currencies per account and master list.

### Organizations and collaboration

- **organizations**: Customer organizations; can be attached to `catalogs`.
- **organizations_users**: Membership of users in organizations (scoped by account).
- **organization_credits**: Tracks credits granted to organizations (ties into billing/transactions).
- **collaborators/managers**: Represented via `users` STI (see `type`).

### Catalog, products, pricing and content

- **catalogs** / **catalogs_products**: Catalogs of products and many-to-many linking.
- **products**: Sellable items; connected to authors, skills, categories, entities, testimonials, etc.
- **product_prices** / **price_tiers**: Price and tiering (see models; schema includes related tables like `line_items`).
- **line_items**: Items inside registrations/orders referencing products.
- **categories** / **categories_products**: Taxonomy for products.
- **entities** / **entities_products**: Additional classification for products; can also link to `rise_up_partners`.
- **authors** / **authors_authorables**: Attribution of authors to content and products.
- **frequently_asked_questions** / **frequently_asked_questions_products**: FAQ content and product links.
- **email_signatures**: Predefined signatures for communications.
- **editable_fields**: Content blocks/fields tied to `pages`.
- **pages**: CMS-like pages for the marketing/catalog side.
- **images/assets**: Via Active Storage tables (see below) and product image support.

### Checkout, registrations and payments

- **registration_requests**: Lead/capture prior to registration/purchase.
- **registrations**: Purchases/enrollments linking users to products; related to invoices and transactions.
- **payment_links** / **payment_links_products**: Payment links and associated products.
- **payment_transactions**: Transaction records (Stripe/Paystack), link to invoices, shops, users.
- **invoices** / **invoice_items**: Invoicing for registrations and subscriptions.
- **subscriptions**: Recurring product subscriptions per user/account; ties to quotes and payment transactions.
- **quotes**: Quoted pricing for subscriptions.
- **refunds** / **application_fee_refunds**: Refund records linked to transactions/products/users.
- **tickets**: Support tickets linked to products and users.

### Shops, billing config and global options

- **shops**: Storefront configuration per account.
- **billing_details**: Company billing info per account.
- **global_configs**: Feature and config toggles per account.
- **app_options** / **app_options_subscriptions**: Feature options and which subscriptions enable them.
- **app_styles**: Branding/theme settings per account.

### LMS integrations

- Rise Up:
  - **rise_up_trainings**, **rise_up_training_paths**, **rise_up_modules**, **rise_up_sessions**, **rise_up_session_groups**, **rise_up_sessions_session_groups**, **rise_up_custom_fields**, **rise_up_custom_headers**, **rise_up_groups**, **rise_up_group_items**, **rise_up_partners**, plus product bindings: **rise_up_products_sessions**, **rise_up_products_session_groups**.
  - Purpose: Mirror Rise Up domain and attach trainings/sessions/groups to products.

- Moodle:
  - **moodle_courses**, **moodle_sections**, **moodle_modules**, **moodle_groups**, **moodle_tenants**.
  - Purpose: Mirror Moodle learning structures per account.

- Canvas Instructure:
  - **canvas_instructure_courses**, **canvas_instructure_sections**, **canvas_instructure_modules**, **canvas_instructure_products_sections**.
  - Purpose: Mirror Canvas domain and connect sections to products.

- ThreeSixtyLearning (in-house learning model):
  - **three_sixty_learning_programs**, **three_sixty_learning_courses**, **three_sixty_learning_courses_programs**,
    **three_sixty_learning_paths**, **three_sixty_learning_steps**, **three_sixty_learning_sessions**, **three_sixty_learning_path_sessions**,
    bindings: **three_sixty_learning_products_sessions**, **three_sixty_learning_products_path_sessions**, grouping: **three_sixty_learning_groups**, **three_sixty_learning_group_items**.

- Yunoo custom learning:
  - **yunoo_courses**, **yunoo_paths**, **yunoo_paths_steps**, **yunoo_custom_field_definitions**, **yunoo_custom_field_values**.

### Skills and tagging

- **skills** and cross-refs: **learning_items_skills** (polymorphic to learning items), **products_skills**.
- **languages_products**: Localization links between products and languages.

### CMS and content storage

- Maglev CMS:
  - **maglev_sites**, **maglev_pages**, **maglev_page_paths**, **maglev_assets**.

- Mobility translations:
  - **mobility_string_translations**, **mobility_text_translations**.

- Active Storage:
  - **active_storage_blobs**, **active_storage_attachments**, **active_storage_variant_records**.

### Access, security and feature flags

- **access_histories**: Records of access events connecting accounts, registrations, and stripe events.
- **forced_revocation_links**: Forced revocation tokens linked to subscriptions/products/organizations.
- **jwt_trackers**: Track JWT identifiers and usage.
- **stripe_events** / **paystack_events**: Webhook/event storage for payment providers.
- **flipper_features** / **flipper_gates**: Feature flagging.
- **opportunities** / **prospects**: CRM-ish entities tied to users and accounts.
- **tickets**: Support tickets linked to products and users.

### Notable join tables

- **catalogs_products**, **categories_products**, **entities_products**, **frequently_asked_questions_products**, **languages_products**,
  **products_skills**, **products_testimonials**, **organizations_users**, LMS bindings listed above.

### Foreign keys (excerpt)

Below is an excerpt of explicit foreign keys to illustrate relationships.

```
accounts_languages.account_id           -> accounts.id
accounts_languages.language_id          -> languages.id
accounts_currencies.account_id          -> accounts.id
accounts_currencies.currency_id         -> currencies.id
active_storage_attachments.blob_id      -> active_storage_blobs.id
active_storage_variant_records.blob_id  -> active_storage_blobs.id
app_options_subscriptions.account_id    -> accounts.id
app_options_subscriptions.app_option_id -> app_options.id
app_styles.account_id                   -> accounts.id
application_fee_refunds.payment_transaction_id -> payment_transactions.id
authors.account_id                      -> accounts.id
authors_authorables.author_id           -> authors.id
billing_details.account_id              -> accounts.id
canvas_instructure_modules.course_id    -> canvas_instructure_courses.id
canvas_instructure_products_sections.section_id -> canvas_instructure_sections.id
canvas_instructure_products_sections.product_id -> products.id
catalogs.account_id                     -> accounts.id
categories.account_id                   -> accounts.id
categories_products.(category_id/product_id/account_id) -> respective tables
editable_fields.page_id                 -> pages.id
entities.account_id                     -> accounts.id
entities.rise_up_partner_id             -> rise_up_partners.id
entities_products.account_id            -> accounts.id
forced_revocation_links.(account_id, organization_id, product_id, subscription_id) -> respective tables
frequently_asked_questions.account_id   -> accounts.id
frequently_asked_questions_products.(faq_id/product_id/account_id) -> respective tables
global_configs.account_id               -> accounts.id
import_jobs.organization_id             -> organizations.id
import_jobs.user_id                     -> users.id
invoices.(account_id, payment_transaction_id, user_id) -> respective tables
languages_products.(language_id, product_id) -> respective tables
learning_items_payment_links.payment_link_id -> payment_links.id
learning_items_skills.(account_id, skill_id) -> respective tables
line_items.product_id                   -> products.id
moodle_*.*                              -> accounts and related moodle tables per schema
opportunities.(account_id, user_id)     -> respective tables
organization_credits.(invoice_id, payment_transaction_id, cancelation_event_id, subscription_id) -> respective tables
organizations.catalog_id                -> catalogs.id (on delete: nullify)
organizations_users.account_id          -> accounts.id
payment_links.(account_id, organization_id, registration_request_id, user_id) -> respective tables
payment_links_products.(account_id, payment_link_id, product_id) -> respective tables
payment_transactions.(account_id, organization_id, payment_link_id, paystack_event_id, shop_id, stripe_event_id, user_id)
paystack_events.(account_id, invoice_id, registration_id, subscription_id)
products.author_id                      -> authors.id
products_skills.(product_id, skill_id)  -> respective tables
products_testimonials.(account_id, product_id, testimonial_id) -> respective tables
quotes.(account_id, user_id)            -> respective tables
refunds.(account_id, payment_transaction_id, product_id, user_id) -> respective tables
registration_requests.(account_id, organization_id, user_id) -> respective tables
registrations.(account_id, invoice_id, payment_transaction_id, product_id, registration_request_id, subscription_id, user_id)
rise_up_*.*                             -> accounts and related Rise Up tables per schema
shops.account_id                        -> accounts.id
skills.account_id                       -> accounts.id
stripe_events.(account_id, invoice_id, registration_id, subscription_id)
subscriptions.(account_id, payment_transaction_id, quote_id, user_id)
testimonials.account_id                 -> accounts.id
three_sixty_learning_*.*                -> accounts and related 360 learning tables per schema
tickets.(product_id, user_id)
training_budget_transactions.(account_id, payment_transaction_id)
user_roles.(user_id, role_id)           -> respective tables
yunoo_*.*                               -> accounts and related yunoo tables per schema
```
