# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2025_12_11_094638) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_stat_statements"
  enable_extension "plpgsql"

  create_table "access_histories", force: :cascade do |t|
    t.bigint "registration_id", null: false
    t.bigint "stripe_event_id"
    t.string "status", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.string "rationale", null: false
    t.bigint "forced_revocation_link_id"
    t.index ["account_id"], name: "index_access_histories_on_account_id"
    t.index ["forced_revocation_link_id"], name: "index_access_histories_on_forced_revocation_link_id"
    t.index ["registration_id"], name: "index_access_histories_on_registration_id"
    t.index ["stripe_event_id"], name: "index_access_histories_on_stripe_event_id"
  end

  create_table "accounts", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "subdomain"
    t.integer "account_owner_id"
    t.string "email"
    t.string "domain", default: "yunoo.io"
    t.string "status", default: "created"
    t.string "payment_mode", default: "test", null: false
    t.string "stripe_account_mode", default: "live"
    t.string "yunoo_google_analytics_measurement_id"
    t.string "sitemap_url"
    t.string "yunoo_google_tag_manager_container_id"
    t.string "human_name"
    t.boolean "auto_sync", default: false, null: false
    t.string "lms_type"
    t.datetime "last_lms_sync_date"
    t.string "individual_stripe_customer_portal_configuration_id"
    t.boolean "demo_status", default: false, null: false
    t.boolean "self_register", default: false, null: false
    t.jsonb "stripe_payment_data"
    t.boolean "stripe_active", default: false, null: false
    t.date "end_free_trial_date"
    t.boolean "subscription_active", default: false, null: false
    t.boolean "blocked", default: false, null: false
    t.string "default_catalog_entity", default: "product", null: false
    t.boolean "sync_moodle_tenant", default: false, null: false
    t.boolean "moodle_competencies_activated", default: true
    t.boolean "rise_up_session_groups_enabled", default: false
    t.string "yunoo_subscription_model", default: "tokens"
    t.string "riseup_mode", default: "production"
    t.string "payment_processor", default: "stripe", null: false
    t.string "rise_up_session_mode", default: "session", null: false
    t.string "invoicing_service", default: "stripe"
    t.string "stripe_checkout_ui_mode", default: "hosted_page"
    t.string "lms_sync_status", default: "never_synced"
    t.string "catalog_mode", default: "single", null: false
    t.string "stripe_account_kind", default: "connected"
    t.jsonb "stripe_checkout_custom_fields_indidividual_configuration", default: {}
    t.jsonb "stripe_checkout_custom_fields_company_configuration", default: {}
    t.boolean "stripe_checkout_phone_number_collection", default: false
    t.string "riseup_cloud", default: "aws"
    t.jsonb "stripe_invoice_data", default: {}
    t.boolean "entity_enabled", default: false, null: false
    t.boolean "b2b_only", default: false, null: false
    t.string "rise_up_company_id", comment: "ID of the Rise Up company associated with the account"
    t.text "rise_up_hmac_webhook_signature_secret_ciphertext"
    t.index ["account_owner_id"], name: "index_accounts_on_account_owner_id"
    t.index ["name"], name: "index_accounts_on_name", unique: true
    t.index ["rise_up_company_id"], name: "index_accounts_on_rise_up_company_id", unique: true
    t.index ["subdomain", "domain"], name: "index_accounts_on_subdomain_and_domain", unique: true
  end

  create_table "accounts_currencies", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "currency_id", null: false
    t.boolean "default", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "currency_id"], name: "index_accounts_currencies_on_account_id_and_currency_id", unique: true
    t.index ["account_id"], name: "index_accounts_currencies_on_account_id"
    t.index ["currency_id"], name: "index_accounts_currencies_on_currency_id"
  end

  create_table "accounts_languages", force: :cascade do |t|
    t.bigint "language_id", null: false
    t.bigint "account_id", null: false
    t.boolean "is_default", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "language_id"], name: "index_accounts_languages_on_account_id_and_language_id", unique: true
    t.index ["account_id"], name: "index_accounts_languages_on_account_id"
    t.index ["language_id"], name: "index_accounts_languages_on_language_id"
  end

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", precision: nil, null: false
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "addresses", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "company_name"
    t.string "line_1"
    t.string "line_2"
    t.string "zipcode"
    t.string "city"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "country"
    t.index ["user_id"], name: "index_addresses_on_user_id"
  end

  create_table "app_options", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "price_cents", default: 0, null: false
    t.string "price_currency", default: "EUR", null: false
  end

  create_table "app_options_subscriptions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "app_option_id", null: false
    t.string "status", default: "active"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_app_options_subscriptions_on_account_id"
    t.index ["app_option_id"], name: "index_app_options_subscriptions_on_app_option_id"
  end

  create_table "app_styles", force: :cascade do |t|
    t.string "btn_primary_background_color", default: "#F26A5B"
    t.string "btn_primary_text_color", default: "#FFFAFC"
    t.string "background_gradient_start", default: "#C25549"
    t.string "background_gradient_end", default: "#C25549"
    t.string "font_href", default: "https://fonts.googleapis.com/css2?family=Open+Sans:ital,wght@0,300..800;1,300..800&display=swap"
    t.string "font_css_rule", default: "'Open Sans', sans-serif;"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "text_color_on_gradient", default: "#FFFFFF"
    t.index ["account_id"], name: "index_app_styles_on_account_id"
  end

  create_table "application_fee_refunds", force: :cascade do |t|
    t.jsonb "stripe_data", default: "{}", null: false
    t.bigint "payment_transaction_id", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["payment_transaction_id"], name: "index_application_fee_refunds_on_payment_transaction_id"
  end

  create_table "arguments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.string "identifier", null: false
    t.index ["account_id"], name: "index_arguments_on_account_id"
    t.index ["identifier", "account_id"], name: "index_arguments_on_identifier_and_account_id", unique: true
  end

  create_table "arguments_argumentables", force: :cascade do |t|
    t.bigint "argument_id", null: false
    t.string "argumentable_type", null: false
    t.bigint "argumentable_id", null: false
    t.index ["argumentable_type", "argumentable_id"], name: "index_arguments_programs_on_argumentable"
  end

  create_table "arguments_programs", id: false, force: :cascade do |t|
    t.bigint "argument_id", null: false
    t.bigint "program_id", null: false
    t.index ["argument_id", "program_id"], name: "index_arguments_programs_on_argument_id_and_program_id"
  end

  create_table "authors", force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "email", null: false
    t.bigint "account_id", null: false
    t.string "twitter_url"
    t.string "linkedin_url"
    t.string "slug"
    t.jsonb "lms_data", default: {}
    t.string "lms_id"
    t.string "lms_name"
    t.string "lms_source"
    t.string "lifecycle", default: "live"
    t.integer "order"
    t.index ["account_id"], name: "index_authors_on_account_id"
    t.index ["email", "account_id"], name: "index_authors_on_email_and_account_id", unique: true
    t.index ["lms_id", "account_id"], name: "index_authors_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_authors_on_slug_and_account_id", unique: true
  end

  create_table "authors_authorables", force: :cascade do |t|
    t.bigint "author_id", null: false
    t.string "authorable_type", null: false
    t.bigint "authorable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_id"], name: "index_author_authorables_on_author"
    t.index ["authorable_type", "authorable_id"], name: "index_author_authorables_on_authorable"
  end

  create_table "billing_details", force: :cascade do |t|
    t.boolean "send_invoice_after_checkout", default: false, null: false
    t.string "company_name"
    t.string "line_1"
    t.string "line_2"
    t.string "city"
    t.string "country"
    t.string "email"
    t.string "postal_code"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "company_number"
    t.string "tax_number"
    t.string "invoice_prefix"
    t.integer "current_increment", default: 0
    t.string "phone"
    t.string "name"
    t.string "first_name"
    t.string "last_name"
    t.string "contact_first_name"
    t.string "contact_last_name"
    t.string "billable_kind", default: "individual"
    t.string "contact_email"
    t.string "contact_phone"
    t.string "billable_type"
    t.bigint "billable_id"
    t.index ["account_id"], name: "index_billing_details_on_account_id"
    t.index ["billable_type", "billable_id"], name: "index_billing_details_on_billable"
  end

  create_table "canvas_instructure_courses", force: :cascade do |t|
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data"
    t.string "lifecycle", default: "live"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["account_id"], name: "index_canvas_instructure_courses_on_account_id"
    t.index ["lms_id", "account_id"], name: "index_canvas_instructure_courses_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_canvas_courses_on_slug_and_account_id", unique: true
  end

  create_table "canvas_instructure_modules", force: :cascade do |t|
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data"
    t.bigint "account_id", null: false
    t.integer "duration_in_minutes", default: 0
    t.integer "position"
    t.string "slug"
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live", null: false
    t.index ["account_id"], name: "index_canvas_instructure_modules_on_account_id"
    t.index ["course_id"], name: "index_canvas_instructure_modules_on_course_id"
    t.index ["lms_id", "account_id"], name: "index_canvas_instructure_modules_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_canvas_instructure_modules_on_slug_and_account_id", unique: true
  end

  create_table "canvas_instructure_products_sections", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.bigint "section_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_canvas_instructure_products_sections_on_account_id"
    t.index ["product_id"], name: "index_canvas_instructure_products_sections_on_product_id"
    t.index ["section_id"], name: "index_products_sections_on_can_section_id"
  end

  create_table "canvas_instructure_sections", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data"
    t.string "lifecycle", default: "live"
    t.boolean "fully_booked", default: false
    t.datetime "start_date"
    t.datetime "end_date"
    t.string "slug"
    t.integer "available_seats_count"
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_canvas_instructure_sections_on_account_id"
    t.index ["course_id"], name: "index_canvas_instructure_sections_on_course_id"
    t.index ["lms_id", "account_id"], name: "index_can_sections_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_canvas_instructure_sections_on_slug_and_account_id", unique: true
  end

  create_table "catalogs", force: :cascade do |t|
    t.string "name"
    t.string "slug"
    t.text "description"
    t.bigint "account_id", null: false
    t.boolean "active_checkout_types_filter", default: true
    t.boolean "active_fundings_filter", default: false
    t.boolean "active_languages_filter", default: true
    t.boolean "active_skills_filter", default: true
    t.boolean "is_default", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "public", default: true
    t.string "access_type", default: "public", null: false
    t.boolean "allow_user_signin", default: true, null: false
    t.boolean "allow_user_signup", default: true, null: false
    t.index ["account_id", "is_default"], name: "index_catalogs_on_account_id_and_is_default", unique: true, where: "(is_default = true)"
    t.index ["account_id"], name: "index_catalogs_on_account_id"
    t.index ["slug", "account_id"], name: "index_catalogs_on_slug_and_account_id", unique: true
  end

  create_table "catalogs_products", force: :cascade do |t|
    t.bigint "catalog_id"
    t.bigint "product_id"
    t.bigint "account_id"
    t.index ["account_id"], name: "index_catalogs_products_on_account_id"
    t.index ["catalog_id", "product_id"], name: "index_catalogs_products_on_catalog_and_product", unique: true
    t.index ["catalog_id"], name: "index_catalogs_products_on_catalog_id"
    t.index ["product_id"], name: "index_catalogs_products_on_product_id"
  end

  create_table "categories", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.string "lms_source"
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id"
    t.boolean "display_image", default: false, null: false
    t.string "lms_name"
    t.string "lifecycle", default: "active"
    t.string "identifier", null: false
    t.index ["account_id", "lms_id"], name: "index_categories_on_account_id_and_lms_id", unique: true, where: "(lms_id IS NOT NULL)"
    t.index ["account_id"], name: "index_categories_on_account_id"
    t.index ["identifier", "account_id"], name: "index_categories_on_identifier_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_categories_on_slug_and_account_id", unique: true
  end

  create_table "categories_products", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "category_id", null: false
    t.bigint "product_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_categories_products_on_account_id"
    t.index ["category_id"], name: "index_categories_products_on_category_id"
    t.index ["product_id"], name: "index_categories_products_on_product_id"
  end

  create_table "currencies", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "country_code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "editable_fields", force: :cascade do |t|
    t.string "label", null: false
    t.string "kind", null: false
    t.text "value"
    t.bigint "page_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.index ["account_id"], name: "index_editable_fields_on_account_id"
    t.index ["label", "page_id"], name: "index_editable_fields_on_label_and_page_id", unique: true
    t.index ["page_id"], name: "index_editable_fields_on_page_id"
  end

  create_table "email_signatures", force: :cascade do |t|
    t.string "singleton_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["singleton_key"], name: "index_email_signatures_on_singleton_key", unique: true
  end

  create_table "entities", force: :cascade do |t|
    t.string "name"
    t.string "slug"
    t.string "color"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "rise_up_partner_id"
    t.integer "position"
    t.index ["account_id"], name: "index_entities_on_account_id"
    t.index ["rise_up_partner_id"], name: "index_entities_on_rise_up_partner_id"
  end

  create_table "entities_products", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id"
    t.bigint "entity_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_entities_products_on_account_id"
    t.index ["entity_id", "product_id"], name: "index_entities_products_on_entity_id_and_product_id", unique: true
    t.index ["entity_id"], name: "index_entities_products_on_entity_id"
    t.index ["product_id"], name: "index_entities_products_on_product_id"
  end

  create_table "faq_items", force: :cascade do |t|
    t.string "question"
    t.text "answer"
    t.integer "position"
  end

  create_table "flipper_features", force: :cascade do |t|
    t.string "key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", force: :cascade do |t|
    t.string "feature_key", null: false
    t.string "key", null: false
    t.string "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true
  end

  create_table "forced_revocation_links", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.bigint "organization_id", null: false
    t.bigint "subscription_id", null: false
    t.date "forced_revocation_date"
    t.integer "required_revocation_count"
    t.string "status", default: "unfullfilled"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_forced_revocation_links_on_account_id"
    t.index ["organization_id"], name: "index_forced_revocation_links_on_organization_id"
    t.index ["product_id"], name: "index_forced_revocation_links_on_product_id"
    t.index ["subscription_id"], name: "index_forced_revocation_links_on_subscription_id"
  end

  create_table "frequently_asked_questions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "identifier", null: false
    t.index ["account_id"], name: "index_frequently_asked_questions_on_account_id"
    t.index ["identifier", "account_id"], name: "index_frequently_asked_questions_on_identifier_and_account_id", unique: true
  end

  create_table "frequently_asked_questions_products", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.bigint "frequently_asked_question_id", null: false
    t.index ["account_id"], name: "index_frequently_asked_questions_products_on_account_id"
    t.index ["frequently_asked_question_id"], name: "index_faqs_products_on_faq_id"
    t.index ["product_id"], name: "index_frequently_asked_questions_products_on_product_id"
  end

  create_table "global_configs", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "stripe_account", default: "{}", null: false
    t.jsonb "stripe_account_link", default: "{}"
    t.text "three_sixty_learning_api_key_ciphertext"
    t.text "three_sixty_learning_company_id_ciphertext"
    t.text "three_sixty_learning_sso_secret_ciphertext"
    t.string "three_sixty_learning_base_url"
    t.boolean "maintenance_mode", default: false, null: false
    t.string "backoffice_language", default: "fr"
    t.boolean "send_customer_confirmation_email", default: false, null: false
    t.string "google_tag_manager_container_id"
    t.boolean "active_languages_filter", default: false, null: false
    t.boolean "active_skills_filter", default: false, null: false
    t.boolean "active_checkout_types_filter", default: false, null: false
    t.boolean "active_fundings_filter", default: false, null: false
    t.string "email_recipients"
    t.string "support_email"
    t.string "support_phone_number"
    t.boolean "show_filters_on_homepage", default: false, null: false
    t.boolean "enable_search", default: false, null: false
    t.text "moodle_api_key_ciphertext"
    t.string "moodle_lms_base_url"
    t.text "rise_up_public_api_key_ciphertext"
    t.text "rise_up_private_api_key_ciphertext"
    t.string "rise_up_base_url"
    t.jsonb "rise_up_access_token_details"
    t.string "rise_up_partner_id"
    t.text "rise_up_sso_secret_ciphertext"
    t.boolean "activate_authors_module", default: false, null: false
    t.integer "subscription_grace_period_in_days", default: 0
    t.integer "revocation_notice_period_in_days", default: 5
    t.text "test_stripe_account_api_key_ciphertext"
    t.text "live_stripe_account_api_key_ciphertext"
    t.string "billing_details_company_name"
    t.string "billing_details_company_number"
    t.string "billing_details_line_1"
    t.string "billing_details_line_2"
    t.string "billing_details_city"
    t.string "billing_details_zip_code"
    t.string "billing_details_country"
    t.string "billing_details_email"
    t.string "billing_details_tax_number"
    t.string "billing_details_invoice_prefix"
    t.boolean "billing_details_send_invoice_after_checkout", default: false, null: false
    t.integer "billing_details_current_increment", default: 0
    t.boolean "stripe_tax", default: false, null: false
    t.boolean "active_google_login", default: false, null: false
    t.boolean "active_facebook_login", default: false, null: false
    t.text "google_map_api_key_ciphertext"
    t.string "timezone", default: "UTC", null: false
    t.string "iban"
    t.string "bic"
    t.string "bank_account_name"
    t.string "canvas_instructure_base_url"
    t.string "default_canvas_instructure_account_id"
    t.text "canvas_api_access_token_ciphertext"
    t.boolean "email_notifications_activated", default: false
    t.string "admin_primary_color", default: "#2E3463"
    t.text "live_paystack_public_key_ciphertext"
    t.text "live_paystack_private_key_ciphertext"
    t.text "test_paystack_public_key_ciphertext"
    t.text "test_paystack_private_key_ciphertext"
    t.string "root_redirect_url"
    t.boolean "enable_contact_page", default: true, null: false
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.text "test_stripe_webhook_signature_ciphertext"
    t.text "live_stripe_webhook_signature_ciphertext"
    t.boolean "active_entities_filter", default: false, null: false
    t.boolean "stripe_checkout_allow_promo_code", default: true
    t.boolean "active_duration_filter", default: false
    t.boolean "active_categories_filter", default: false, null: false
    t.text "moodle_jwt_private_key_pem_ciphertext"
    t.text "moodle_jwt_public_key_pem"
    t.index ["account_id"], name: "index_global_configs_on_account_id"
    t.index ["stripe_account"], name: "index_global_configs_on_stripe_account", using: :gin
    t.index ["stripe_account_link"], name: "index_global_configs_on_stripe_account_link", using: :gin
  end

  create_table "groups", force: :cascade do |t|
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lms_data"], name: "index_groups_on_lms_data", using: :gin
  end

  create_table "import_jobs", force: :cascade do |t|
    t.string "status"
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_import_jobs_on_organization_id"
    t.index ["user_id"], name: "index_import_jobs_on_user_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.string "from_company_name"
    t.string "from_tax_number"
    t.string "from_line_1"
    t.string "from_line_2"
    t.string "from_city"
    t.string "from_country"
    t.string "from_postal_code"
    t.string "from_email"
    t.string "to_full_name"
    t.string "to_line_1"
    t.string "to_line_2"
    t.string "to_city"
    t.string "to_country"
    t.string "to_postal_code"
    t.string "to_email"
    t.string "to_phone"
    t.string "status", default: "draft"
    t.string "to_tax_number"
    t.integer "total_tax_cents"
    t.integer "total_without_tax_cents"
    t.integer "total_with_tax_cents"
    t.string "currency"
    t.bigint "user_id", null: false
    t.bigint "payment_transaction_id"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "number"
    t.string "from_company_number"
    t.integer "total_discount_cents"
    t.integer "total_with_tax_and_discount_cents", default: 0, null: false
    t.string "total_with_tax_and_discount_currency", default: "EUR", null: false
    t.jsonb "stripe_data", default: {}
    t.bigint "quote_id"
    t.string "stripe_invoice_id"
    t.string "billable_type", null: false
    t.bigint "billable_id", null: false
    t.string "originator_type"
    t.bigint "originator_id"
    t.string "to_first_name"
    t.string "to_last_name"
    t.string "to_company_name"
    t.string "to_contact_first_name"
    t.string "to_contact_last_name"
    t.string "billable_kind", default: "individual"
    t.string "to_contact_email"
    t.string "to_contact_phone"
    t.string "to_company_number"
    t.string "paystack_invoice_id"
    t.jsonb "paystack_data"
    t.string "purchase_order_number"
    t.index ["account_id"], name: "index_invoices_on_account_id"
    t.index ["billable_type", "billable_id"], name: "index_invoices_on_billable"
    t.index ["originator_id", "originator_type"], name: "index_invoices_on_originator_id_and_originator_type", unique: true, where: "((originator_type)::text = ANY (ARRAY[('PaymentTransaction'::character varying)::text, ('Quote'::character varying)::text]))"
    t.index ["originator_type", "originator_id"], name: "index_invoices_on_originator_type_and_originator_id"
    t.index ["payment_transaction_id"], name: "index_invoices_on_payment_transaction_id", unique: true
    t.index ["quote_id"], name: "index_invoices_on_quote_id"
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "jwt_trackers", force: :cascade do |t|
    t.string "jti"
    t.datetime "used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "languages", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.boolean "rtl", default: false, null: false
    t.index ["code"], name: "index_languages_on_code", unique: true
    t.index ["name"], name: "index_languages_on_name", unique: true
    t.index ["slug"], name: "index_languages_on_slug", unique: true
  end

  create_table "languages_products", force: :cascade do |t|
    t.bigint "language_id", null: false
    t.bigint "product_id", null: false
    t.index ["language_id"], name: "index_languages_products_on_language_id"
    t.index ["product_id"], name: "index_languages_products_on_product_id"
  end

  create_table "learning_items_payment_links", force: :cascade do |t|
    t.string "learning_item_type", null: false
    t.bigint "learning_item_id", null: false
    t.bigint "payment_link_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["learning_item_type", "learning_item_id"], name: "index_learning_items_payment_links_on_learning_item"
    t.index ["payment_link_id"], name: "index_learning_items_payment_links_on_payment_link_id"
  end

  create_table "learning_items_skills", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "visible", default: true, null: false
    t.string "learning_item_type"
    t.bigint "learning_item_id"
    t.index ["account_id"], name: "index_learning_items_skills_on_account_id"
    t.index ["learning_item_type", "learning_item_id"], name: "index_programs_skills_on_learning_item"
    t.index ["skill_id", "learning_item_id", "learning_item_type"], name: "index_learning_items_skills_on_skill_id_item_id_type", unique: true
    t.index ["skill_id"], name: "index_learning_items_skills_on_skill_id"
  end

  create_table "legal_notice_acceptances", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_legal_notice_acceptances_on_user_id"
  end

  create_table "line_items", force: :cascade do |t|
    t.string "description"
    t.integer "total_without_tax_cents"
    t.string "currency"
    t.integer "quantity"
    t.decimal "vat_rate"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "product_id"
    t.string "line_itemable_type"
    t.bigint "line_itemable_id"
    t.bigint "account_id", null: false
    t.index ["line_itemable_type", "line_itemable_id"], name: "index_invoice_items_on_line_itemable"
    t.index ["product_id"], name: "index_line_items_on_product_id"
  end

  create_table "maglev_assets", force: :cascade do |t|
    t.string "filename"
    t.string "content_type"
    t.integer "width"
    t.integer "height"
    t.integer "byte_size"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "maglev_site_id"
    t.index ["maglev_site_id"], name: "index_maglev_assets_on_maglev_site_id"
  end

  create_table "maglev_page_paths", force: :cascade do |t|
    t.bigint "maglev_page_id"
    t.string "locale", null: false
    t.string "value", null: false
    t.boolean "canonical", default: true
    t.bigint "maglev_site_id"
    t.index ["canonical", "locale", "value"], name: "canonical_speed"
    t.index ["canonical", "maglev_page_id", "locale"], name: "scoped_canonical_speed"
    t.index ["maglev_page_id"], name: "index_maglev_page_paths_on_maglev_page_id"
    t.index ["maglev_site_id", "canonical", "locale", "value"], name: "site_page_path_uniqueness", unique: true
    t.index ["maglev_site_id"], name: "index_maglev_page_paths_on_maglev_site_id"
  end

  create_table "maglev_pages", force: :cascade do |t|
    t.boolean "visible", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "title_translations", default: {}
    t.jsonb "seo_title_translations", default: {}
    t.jsonb "meta_description_translations", default: {}
    t.jsonb "sections_translations", default: {}
    t.integer "lock_version"
    t.jsonb "og_title_translations", default: {}
    t.jsonb "og_description_translations", default: {}
    t.jsonb "og_image_url_translations", default: {}
    t.bigint "maglev_site_id"
    t.index ["maglev_site_id"], name: "index_maglev_pages_on_maglev_site_id"
  end

  create_table "maglev_sites", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "locales", default: []
    t.jsonb "sections_translations", default: {}
    t.integer "lock_version"
    t.jsonb "style", default: []
    t.string "siteable_type"
    t.bigint "siteable_id"
    t.string "handle"
    t.string "theme_id"
    t.string "domain"
    t.index ["siteable_type", "siteable_id"], name: "index_maglev_sites_on_siteable"
  end

  create_table "mobility_string_translations", force: :cascade do |t|
    t.string "locale", null: false
    t.string "key", null: false
    t.string "value"
    t.string "translatable_type"
    t.bigint "translatable_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["translatable_id", "translatable_type", "key"], name: "index_mobility_string_translations_on_translatable_attribute"
    t.index ["translatable_id", "translatable_type", "locale", "key"], name: "index_mobility_string_translations_on_keys", unique: true
    t.index ["translatable_type", "key", "value", "locale"], name: "index_mobility_string_translations_on_query_keys"
  end

  create_table "mobility_text_translations", force: :cascade do |t|
    t.string "locale", null: false
    t.string "key", null: false
    t.text "value"
    t.string "translatable_type"
    t.bigint "translatable_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["translatable_id", "translatable_type", "key"], name: "index_mobility_text_translations_on_translatable_attribute"
    t.index ["translatable_id", "translatable_type", "locale", "key"], name: "index_mobility_text_translations_on_keys", unique: true
  end

  create_table "moodle_courses", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lms_id", null: false
    t.datetime "start_date"
    t.datetime "end_date"
    t.boolean "fully_booked", default: false, null: false
    t.integer "available_seats_count"
    t.string "lms_name"
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.boolean "display_in_catalog", default: true
    t.index ["account_id"], name: "index_moodle_courses_on_account_id"
    t.index ["lms_data"], name: "index_moodle_courses_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_moodle_courses_on_lms_id_and_account_id"
    t.index ["slug", "account_id"], name: "index_moodle_courses_on_slug_and_account_id", unique: true
  end

  create_table "moodle_groups", force: :cascade do |t|
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data", null: false
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_moodle_groups_on_account_id"
    t.index ["lms_id", "account_id"], name: "index_moodle_groups_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_moodle_groups_on_slug_and_account_id", unique: true
  end

  create_table "moodle_modules", force: :cascade do |t|
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data", null: false
    t.bigint "account_id", null: false
    t.integer "duration_in_minutes", default: 0
    t.integer "position"
    t.bigint "section_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live"
    t.index ["account_id"], name: "index_moodle_modules_on_account_id"
    t.index ["lms_id", "account_id"], name: "index_moodle_modules_on_lms_id_and_account_id", unique: true
    t.index ["section_id"], name: "index_moodle_modules_on_section_id"
  end

  create_table "moodle_sections", force: :cascade do |t|
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data", null: false
    t.bigint "account_id", null: false
    t.integer "position"
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "duration_in_minutes", default: 0
    t.string "lifecycle", default: "live"
    t.index ["account_id"], name: "index_moodle_sections_on_account_id"
    t.index ["course_id"], name: "index_moodle_sections_on_course_id"
    t.index ["lms_id", "account_id"], name: "index_moodle_sections_on_lms_id_and_account_id", unique: true
  end

  create_table "moodle_tenants", force: :cascade do |t|
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data"
    t.string "lifecycle", default: "live"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["account_id"], name: "index_moodle_tenants_on_account_id"
    t.index ["lms_id", "account_id"], name: "index_moodle_tenants_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_moodle_tenants_on_slug_and_account_id", unique: true
  end

  create_table "opportunities", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "user_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "data", default: {}
    t.index ["account_id"], name: "index_opportunities_on_account_id"
    t.index ["user_id"], name: "index_opportunities_on_user_id"
  end

  create_table "organization_credits", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "organization_id", null: false
    t.bigint "payment_transaction_id"
    t.bigint "product_id"
    t.string "status", default: "valid"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "used_at", precision: nil
    t.bigint "account_id", null: false
    t.bigint "subscription_id"
    t.bigint "cancelation_event_id"
    t.datetime "canceled_at"
    t.integer "relative_expiration_duration_in_days"
    t.date "absolute_expiration_date"
    t.string "kind"
    t.boolean "swappable", default: false, null: false
    t.datetime "expired_at"
    t.bigint "invoice_id"
    t.index ["account_id"], name: "index_organization_credits_on_account_id"
    t.index ["cancelation_event_id"], name: "index_organization_credits_on_cancelation_event_id"
    t.index ["invoice_id"], name: "index_organization_credits_on_invoice_id"
    t.index ["organization_id"], name: "index_organization_credits_on_organization_id"
    t.index ["payment_transaction_id"], name: "index_organization_credits_on_payment_transaction_id"
    t.index ["product_id"], name: "index_organization_credits_on_product_id"
    t.index ["subscription_id"], name: "index_organization_credits_on_subscription_id"
    t.index ["user_id"], name: "index_organization_credits_on_user_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name", null: false
    t.string "learners_count"
    t.string "phone"
    t.text "message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "create_collaborator_on_lms_from_import", default: false, null: false
    t.boolean "allow_buy_budget", default: false, null: false
    t.boolean "enable_collaborator_upload", default: false, null: false
    t.string "management_mode", default: "buy"
    t.string "tax_number"
    t.string "lifecycle", default: "live"
    t.jsonb "stripe_data", default: {}
    t.string "stripe_live_customer_id"
    t.string "stripe_test_customer_id"
    t.string "email"
    t.boolean "allow_quote_requests", default: false, null: false
    t.bigint "catalog_id"
    t.string "paystack_live_customer_id"
    t.string "paystack_test_customer_id"
    t.boolean "multilingual", default: false
    t.index ["account_id"], name: "index_organizations_on_account_id"
    t.index ["catalog_id"], name: "index_organizations_on_catalog_id"
  end

  create_table "organizations_users", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.index ["account_id"], name: "index_organizations_users_on_account_id"
    t.index ["organization_id", "user_id"], name: "index_organizations_users_on_organization_id_and_user_id", unique: true
    t.index ["organization_id"], name: "index_organizations_users_on_organization_id"
    t.index ["user_id"], name: "index_organizations_users_on_user_id"
  end

  create_table "pages", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.string "kind"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.text "meta_description"
    t.text "og_description"
    t.text "seo_title"
    t.text "og_title"
    t.index ["account_id"], name: "index_pages_on_account_id"
    t.index ["name", "account_id"], name: "index_pages_on_name_and_account_id", unique: true
  end

  create_table "payment_links", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name"
    t.text "description"
    t.string "cancel_url"
    t.string "success_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "organization_id"
    t.bigint "user_id", null: false
    t.bigint "registration_request_id"
    t.string "status", default: "pending", null: false
    t.string "post_payment_action"
    t.integer "remainder_to_pay_cents"
    t.index ["account_id"], name: "index_payment_links_on_account_id"
    t.index ["organization_id"], name: "index_payment_links_on_organization_id"
    t.index ["registration_request_id"], name: "index_payment_links_on_registration_request_id"
    t.index ["user_id"], name: "index_payment_links_on_user_id"
  end

  create_table "payment_links_products", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "payment_link_id", null: false
    t.bigint "product_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_payment_links_products_on_account_id"
    t.index ["payment_link_id"], name: "index_payment_links_products_on_payment_link_id"
    t.index ["product_id"], name: "index_payment_links_products_on_product_id"
  end

  create_table "payment_transactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "shop_id", null: false
    t.jsonb "stripe_payment_intent", default: "{}"
    t.jsonb "stripe_checkout_session", default: "{}", null: false
    t.integer "application_fee_amount"
    t.integer "total_with_tax_cents"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.bigint "stripe_event_id"
    t.string "stripe_checkout_session_id"
    t.integer "total_without_tax_cents", default: 0, null: false
    t.integer "total_discount_cents", default: 0, null: false
    t.integer "total_tax_cents", default: 0, null: false
    t.integer "total_with_tax_and_discount_cents", default: 0, null: false
    t.bigint "organization_id"
    t.string "mode"
    t.bigint "payment_link_id"
    t.bigint "paystack_event_id"
    t.jsonb "paystack_data"
    t.jsonb "paystack_payment_page", default: {}
    t.index ["account_id"], name: "index_payment_transactions_on_account_id"
    t.index ["organization_id"], name: "index_payment_transactions_on_organization_id"
    t.index ["payment_link_id"], name: "index_payment_transactions_on_payment_link_id"
    t.index ["paystack_event_id"], name: "index_payment_transactions_on_paystack_event_id"
    t.index ["shop_id"], name: "index_payment_transactions_on_shop_id"
    t.index ["stripe_checkout_session_id"], name: "index_payment_transactions_on_stripe_checkout_session_id"
    t.index ["stripe_event_id"], name: "index_payment_transactions_on_stripe_event_id", unique: true
    t.index ["user_id"], name: "index_payment_transactions_on_user_id"
  end

  create_table "paystack_events", force: :cascade do |t|
    t.jsonb "data", null: false
    t.datetime "processed_at"
    t.bigint "account_id", null: false
    t.bigint "invoice_id"
    t.bigint "registration_id"
    t.bigint "subscription_id"
    t.string "paystack_event_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_paystack_events_on_account_id"
    t.index ["invoice_id"], name: "index_paystack_events_on_invoice_id"
    t.index ["paystack_event_id"], name: "index_paystack_events_on_paystack_event_id", unique: true
    t.index ["registration_id"], name: "index_paystack_events_on_registration_id"
    t.index ["subscription_id"], name: "index_paystack_events_on_subscription_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "learning_item_type"
    t.integer "learning_item_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.integer "default_price_with_tax_cents", default: 0
    t.string "acquisition_mode", default: "payment"
    t.string "price_recurring_interval"
    t.string "stripe_live_product_id"
    t.string "stripe_live_price_id"
    t.integer "position"
    t.string "stripe_product_name"
    t.string "stripe_product_description"
    t.integer "ranking_percentage"
    t.integer "default_price_without_tax_cents", default: 0
    t.string "payment_mode", default: "test"
    t.string "display_price_kind", default: "price_without_tax"
    t.string "stripe_test_product_id"
    t.string "stripe_test_price_id"
    t.string "cpf_training_url"
    t.string "funding"
    t.string "sessions_selection_mode"
    t.integer "duration_in_minutes", default: 0
    t.bigint "author_id"
    t.boolean "display_image", default: true, null: false
    t.string "slug"
    t.jsonb "price_cents_currencies"
    t.jsonb "publication_status"
    t.boolean "is_published", default: false, null: false
    t.jsonb "price_tiers"
    t.boolean "redirect_to_contact_form_for_registration", default: false, null: false
    t.boolean "quote_request", default: false, null: false
    t.boolean "allow_registration_request", default: false, null: false
    t.boolean "allow_online_payment", default: false, null: false
    t.boolean "show_price_details", default: true, null: false
    t.boolean "invoice_request", default: false
    t.string "paystack_test_product_id"
    t.string "paystack_live_product_id"
    t.string "paystack_product_name"
    t.string "paystack_product_description"
    t.string "paystack_test_plan_id"
    t.string "paystack_live_plan_id"
    t.integer "product_access_period_in_days"
    t.datetime "activation_date"
    t.boolean "show_learning_item_content", default: true, null: false
    t.boolean "allow_registration_on_rise_up_waiting_list", default: false, null: false
    t.index ["account_id"], name: "index_products_on_account_id"
    t.index ["author_id"], name: "index_products_on_author_id"
    t.index ["slug", "account_id"], name: "index_products_on_slug_and_account_id", unique: true
  end

  create_table "products_skills", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.bigint "product_id", null: false
    t.index ["product_id"], name: "index_products_skills_on_product_id"
    t.index ["skill_id"], name: "index_products_skills_on_skill_id"
  end

  create_table "products_testimonials", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.bigint "testimonial_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_products_testimonials_on_account_id"
    t.index ["product_id"], name: "index_products_testimonials_on_product_id"
    t.index ["testimonial_id"], name: "index_products_testimonials_on_testimonial_id"
  end

  create_table "programs", force: :cascade do |t|
    t.string "title"
    t.string "headline"
    t.text "description"
    t.integer "duration_in_hours"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "featured"
    t.jsonb "lms_data", default: "{}", null: false
    t.bigint "author_id"
    t.boolean "published", default: false
    t.string "dpc_number"
    t.integer "position"
    t.text "goals"
    t.index ["author_id"], name: "index_programs_on_author_id"
    t.index ["lms_data"], name: "index_programs_on_lms_data", using: :gin
  end

  create_table "prospects", force: :cascade do |t|
    t.string "sellsy_prospect_id"
    t.string "third_name"
    t.string "third_type"
    t.string "contact_name"
    t.string "contact_forename"
    t.string "contact_email"
    t.string "contact_mobile"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "third_email"
  end

  create_table "quotes", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "to_company_name"
    t.string "to_first_name"
    t.string "to_last_name"
    t.string "to_email"
    t.string "stripe_quote_id"
    t.string "phone_number"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "stripe_data", default: {}
    t.string "status", default: "draft"
    t.bigint "user_id", null: false
    t.string "city"
    t.string "to_country"
    t.string "to_line_1"
    t.string "to_line_2"
    t.string "to_phone", null: false
    t.string "to_postal_code"
    t.string "to_tax_number"
    t.string "billable_type", null: false
    t.bigint "billable_id", null: false
    t.string "number"
    t.datetime "expires_at"
    t.integer "total_cents"
    t.integer "total_tax_cents"
    t.integer "total_discount_cents"
    t.integer "subtotal_cents"
    t.string "currency"
    t.string "billable_kind", default: "individual"
    t.string "to_city"
    t.string "to_company_number"
    t.string "to_contact_email"
    t.string "to_contact_first_name"
    t.string "to_contact_last_name"
    t.string "to_contact_phone"
    t.string "from_city"
    t.string "from_company_name"
    t.string "from_company_number"
    t.string "from_country"
    t.string "from_email"
    t.string "from_line_1"
    t.string "from_line_2"
    t.string "from_postal_code"
    t.string "from_tax_number"
    t.integer "total_without_tax_cents"
    t.integer "total_with_tax_cents"
    t.integer "total_with_tax_and_discount_cents", default: 0, null: false
    t.string "to_full_name"
    t.string "purchase_order_number"
    t.datetime "accepted_at"
    t.datetime "canceled_at"
    t.index ["account_id"], name: "index_quotes_on_account_id"
    t.index ["billable_type", "billable_id"], name: "index_quotes_on_billable"
    t.index ["user_id"], name: "index_quotes_on_user_id"
  end

  create_table "recommendable_products_recommended_products", force: :cascade do |t|
    t.integer "recommendable_product_id", null: false
    t.integer "recommended_product_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["recommendable_product_id", "recommended_product_id"], name: "recommendable_recommended_products", unique: true
  end

  create_table "refunds", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.bigint "payment_transaction_id", null: false
    t.bigint "user_id", null: false
    t.jsonb "stripe_refund", default: "{}", null: false
    t.string "learning_item_type"
    t.bigint "learning_item_id"
    t.index ["account_id"], name: "index_refunds_on_account_id"
    t.index ["learning_item_type", "learning_item_id"], name: "index_refunds_on_learning_item"
    t.index ["payment_transaction_id"], name: "index_refunds_on_payment_transaction_id"
    t.index ["product_id"], name: "index_refunds_on_product_id"
    t.index ["user_id"], name: "index_refunds_on_user_id"
  end

  create_table "registration_requests", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "organization_id"
    t.bigint "user_id", null: false
    t.string "status", default: "pending", null: false
    t.jsonb "data", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "billable_id"
    t.string "billable_type"
    t.string "billable_kind", default: "individual"
    t.jsonb "stripe_payment_link_data", default: {}
    t.text "rejection_reason"
    t.index ["account_id"], name: "index_registration_requests_on_account_id"
    t.index ["billable_id", "billable_type"], name: "index_registration_requests_on_billable_id_and_billable_type"
    t.index ["organization_id"], name: "index_registration_requests_on_organization_id"
    t.index ["user_id"], name: "index_registration_requests_on_user_id"
  end

  create_table "registrations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "closed_at", precision: nil
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.bigint "payment_transaction_id"
    t.string "learning_item_type"
    t.bigint "learning_item_id"
    t.bigint "product_id"
    t.string "stripe_subscription_id"
    t.datetime "last_granted_at", precision: nil
    t.datetime "last_revoked_at", precision: nil
    t.string "access_status"
    t.bigint "stripe_revokation_event_id"
    t.bigint "organization_credit_id"
    t.bigint "training_budget_transaction_id"
    t.bigint "organization_id"
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id"
    t.string "stripe_subscription_status"
    t.bigint "subscription_id"
    t.bigint "invoice_id"
    t.bigint "registration_request_id"
    t.string "source", default: "rum", null: false
    t.string "lifecycle", default: "live", null: false
    t.index ["account_id", "lms_id"], name: "index_registrations_on_account_id_and_lms_id", unique: true, where: "(lms_id IS NOT NULL)"
    t.index ["account_id"], name: "index_registrations_on_account_id"
    t.index ["invoice_id"], name: "index_registrations_on_invoice_id"
    t.index ["learning_item_type", "learning_item_id"], name: "index_registrations_on_learning_item"
    t.index ["organization_credit_id"], name: "index_registrations_on_organization_credit_id"
    t.index ["organization_id"], name: "index_registrations_on_organization_id"
    t.index ["payment_transaction_id"], name: "index_registrations_on_payment_transaction_id"
    t.index ["product_id"], name: "index_registrations_on_product_id"
    t.index ["registration_request_id"], name: "index_registrations_on_registration_request_id"
    t.index ["stripe_revokation_event_id"], name: "index_registrations_on_stripe_revokation_event_id"
    t.index ["subscription_id"], name: "index_registrations_on_subscription_id"
    t.index ["training_budget_transaction_id"], name: "index_registrations_on_training_budget_transaction_id"
    t.index ["user_id", "learning_item_type", "learning_item_id"], name: "index_registrations_on_user_and_learning_item"
    t.index ["user_id"], name: "index_registrations_on_user_id"
  end

  create_table "rise_up_custom_fields", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_name"
    t.string "lms_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live"
    t.index ["account_id"], name: "index_rise_up_custom_fields_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_custom_fields_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_custom_fields_on_lms_id_and_account_id", unique: true
    t.index ["lms_name", "account_id"], name: "index_custom_fields_on_lms_name_and_account_id", unique: true
  end

  create_table "rise_up_custom_headers", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "embedded_url"
    t.string "tab_name", null: false
    t.string "lms_name"
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id", null: false
    t.string "slug"
    t.string "lifecycle", default: "live"
    t.string "kind", default: "standalone", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "parent_id"
    t.boolean "full_width", default: false
    t.boolean "hide_breadcrumb", default: false
    t.boolean "open_in_new_window", default: false
    t.string "jwt_secret_key_kind", default: "rise_up"
    t.index ["account_id"], name: "index_rise_up_custom_headers_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_custom_headers_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_custom_headers_on_lms_id_and_account_id", unique: true
    t.index ["parent_id"], name: "index_rise_up_custom_headers_on_parent_id"
    t.index ["slug", "account_id"], name: "index_rise_up_custom_headers_on_slug_and_account_id", unique: true
  end

  create_table "rise_up_group_items", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.string "item_type", null: false
    t.bigint "item_id", null: false
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_rise_up_group_items_on_account_id"
    t.index ["group_id"], name: "index_rise_up_group_items_on_group_id"
    t.index ["item_type", "item_id"], name: "index_rise_up_group_items_on_item"
  end

  create_table "rise_up_groups", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_name"
    t.string "lms_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_rise_up_groups_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_groups_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_groups_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_rise_up_groups_on_slug_and_account_id", unique: true
  end

  create_table "rise_up_modules", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "rise_up_training_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id", null: false
    t.string "lms_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "duration_in_hours", default: 0
    t.integer "duration_in_minutes", default: 0
    t.integer "position"
    t.string "lifecycle", default: "live"
    t.index ["account_id"], name: "index_rise_up_modules_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_modules_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_modules_on_lms_id_and_account_id", unique: true
    t.index ["rise_up_training_id"], name: "index_rise_up_modules_on_rise_up_training_id"
  end

  create_table "rise_up_partners", force: :cascade do |t|
    t.string "slug"
    t.string "lms_id"
    t.string "lms_name"
    t.jsonb "lms_data"
    t.string "lifecycle", default: "live"
    t.string "color"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_rise_up_partners_on_account_id"
    t.index ["lms_id", "account_id"], name: "index_rise_up_partners_on_lms_id_and_account_id", unique: true
  end

  create_table "rise_up_partners_training_paths", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "partner_id", null: false
    t.bigint "training_path_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "partner_id", "training_path_id"], name: "index_unique_partners_training_paths", unique: true
    t.index ["account_id"], name: "index_rise_up_partners_training_paths_on_account_id"
    t.index ["partner_id"], name: "index_rise_up_partners_training_paths_on_partner_id"
    t.index ["training_path_id"], name: "index_rise_up_partners_training_paths_on_training_path_id"
  end

  create_table "rise_up_partners_trainings", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "partner_id", null: false
    t.bigint "training_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "partner_id", "training_id"], name: "index_unique_partners_trainings", unique: true
    t.index ["account_id"], name: "index_rise_up_partners_trainings_on_account_id"
    t.index ["partner_id"], name: "index_rise_up_partners_trainings_on_partner_id"
    t.index ["training_id"], name: "index_rise_up_partners_trainings_on_training_id"
  end

  create_table "rise_up_products_session_groups", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.bigint "rise_up_session_group_id", null: false
    t.index ["account_id"], name: "index_rise_up_products_session_groups_on_account_id"
    t.index ["product_id"], name: "index_rise_up_products_session_groups_on_product_id"
    t.index ["rise_up_session_group_id"], name: "index_table_rise_up_products_session_groups_on_session_group_id"
  end

  create_table "rise_up_products_sessions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "product_id", null: false
    t.bigint "rise_up_session_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_rise_up_products_sessions_on_account_id"
    t.index ["product_id"], name: "index_rise_up_products_sessions_on_product_id"
    t.index ["rise_up_session_id"], name: "index_rise_up_products_sessions_on_rise_up_session_id"
  end

  create_table "rise_up_session_groups", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "rise_up_training_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id", null: false
    t.datetime "start_date"
    t.datetime "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "available_seats_count"
    t.boolean "fully_booked", default: false, null: false
    t.string "lms_name"
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_rise_up_session_groups_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_session_groups_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_session_groups_on_lms_id_and_account_id", unique: true
    t.index ["rise_up_training_id"], name: "index_rise_up_session_groups_on_rise_up_training_id"
    t.index ["slug", "account_id"], name: "index_rise_up_session_groups_on_slug_and_account_id", unique: true
  end

  create_table "rise_up_sessions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "rise_up_training_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id", null: false
    t.datetime "start_date"
    t.datetime "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "fully_booked", default: false, null: false
    t.integer "available_seats_count"
    t.string "lifecycle", default: "live"
    t.string "lms_name"
    t.string "slug"
    t.index ["account_id"], name: "index_rise_up_sessions_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_sessions_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_sessions_on_lms_id_and_account_id", unique: true
    t.index ["rise_up_training_id"], name: "index_rise_up_sessions_on_rise_up_training_id"
    t.index ["slug", "account_id"], name: "index_rise_up_sessions_on_slug_and_account_id", unique: true
  end

  create_table "rise_up_sessions_session_groups", force: :cascade do |t|
    t.bigint "rise_up_session_group_id", null: false
    t.bigint "rise_up_session_id", null: false
    t.index ["rise_up_session_group_id", "rise_up_session_id"], name: "index_ru_sessions_sess_groups_on_sess_group_id_and_sess_id", unique: true
    t.index ["rise_up_session_group_id"], name: "index_rise_up_sessions_session_groups_on_session_group_id"
    t.index ["rise_up_session_id"], name: "index_rise_up_sessions_session_groups_on_rise_up_session_id"
  end

  create_table "rise_up_training_paths", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "lms_name"
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_rise_up_training_paths_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_training_paths_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_training_paths_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_rise_up_training_paths_on_slug_and_account_id", unique: true
  end

  create_table "rise_up_trainings", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id", null: false
    t.string "lms_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_rise_up_trainings_on_account_id"
    t.index ["lms_data"], name: "index_rise_up_trainings_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_rise_up_trainings_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_rise_up_trainings_on_slug_and_account_id", unique: true
  end

  create_table "rise_up_trainings_training_paths", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "visible", default: true, null: false
    t.bigint "training_id", null: false
    t.bigint "training_path_id", null: false
    t.integer "position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_rise_up_trainings_training_paths_on_account_id"
    t.index ["training_id"], name: "index_rise_up_trainings_training_paths_on_training_id"
    t.index ["training_path_id"], name: "index_rise_up_trainings_training_paths_on_training_path_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_roles_on_name", unique: true
  end

  create_table "shops", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "current_month_revenue", default: 0
    t.integer "total_revenue", default: 0
    t.jsonb "payment_config", default: {"fixed_fee"=>0.0, "first_tier_percentage"=>0.0, "third_tier_percentage"=>0.0, "second_tier_percentage"=>0.0, "low_monthly_revenue_limit"=>100000, "high_monthly_revenue_limit"=>1000000}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "total_application_fee_amount", default: 0
    t.index ["account_id"], name: "index_shops_on_account_id"
  end

  create_table "skills", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.integer "order"
    t.string "lms_id"
    t.string "lms_source"
    t.string "lifecycle", default: "live"
    t.string "lms_name"
    t.string "identifier", null: false
    t.index ["account_id"], name: "index_skills_on_account_id"
    t.index ["identifier", "account_id"], name: "index_skills_on_identifier_and_account_id", unique: true
    t.index ["lms_data"], name: "index_skills_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_skills_on_lms_id_and_account_id", unique: true, where: "(lms_id IS NOT NULL)"
    t.index ["slug", "account_id"], name: "index_skills_on_slug_and_account_id", unique: true
  end

  create_table "stripe_events", force: :cascade do |t|
    t.string "stripe_event_id"
    t.datetime "processed_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.jsonb "data", default: "{}", null: false
    t.bigint "registration_id"
    t.bigint "subscription_id"
    t.bigint "invoice_id"
    t.index ["account_id"], name: "index_stripe_events_on_account_id"
    t.index ["data"], name: "index_stripe_events_on_data", using: :gin
    t.index ["invoice_id"], name: "index_stripe_events_on_invoice_id"
    t.index ["registration_id"], name: "index_stripe_events_on_registration_id"
    t.index ["stripe_event_id"], name: "index_stripe_events_on_stripe_event_id", unique: true
    t.index ["subscription_id"], name: "index_stripe_events_on_subscription_id"
  end

  create_table "subscriptions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "stripe_id", null: false
    t.jsonb "stripe_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.datetime "current_period_start"
    t.datetime "current_period_end"
    t.datetime "canceled_at"
    t.datetime "cancel_at"
    t.datetime "start_date"
    t.string "status"
    t.bigint "payment_transaction_id"
    t.bigint "quote_id"
    t.index ["account_id"], name: "index_subscriptions_on_account_id"
    t.index ["payment_transaction_id"], name: "index_subscriptions_on_payment_transaction_id"
    t.index ["quote_id"], name: "index_subscriptions_on_quote_id"
    t.index ["stripe_id"], name: "index_subscriptions_on_stripe_id", unique: true
    t.index ["user_id"], name: "index_subscriptions_on_user_id"
  end

  create_table "test_models", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "testimonials", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "learner_full_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "identifier", null: false
    t.index ["account_id"], name: "index_testimonials_on_account_id"
    t.index ["identifier", "account_id"], name: "index_testimonials_on_identifier_and_account_id", unique: true
  end

  create_table "three_sixty_learning_courses", force: :cascade do |t|
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "duration_in_minutes", default: 0
    t.bigint "account_id"
    t.string "lms_id"
    t.string "lms_name"
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_three_sixty_learning_courses_on_account_id"
    t.index ["lms_data"], name: "index_three_sixty_learning_courses_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_three_sixty_learning_courses_on_lms_id_and_account_id", unique: true
  end

  create_table "three_sixty_learning_courses_programs", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.bigint "program_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "position"
    t.string "preview_video_url"
    t.bigint "account_id", null: false
    t.boolean "visible", default: true, null: false
    t.index ["account_id"], name: "index_360_courses_programs_on_account_id"
    t.index ["course_id", "program_id"], name: "index_courses_programs_on_course_id_and_program_id", unique: true
    t.index ["course_id"], name: "index_360_courses_programs_on_course_id"
    t.index ["program_id"], name: "index_360_courses_programs_on_program_id"
  end

  create_table "three_sixty_learning_custom_fields", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.string "lms_id"
    t.string "lms_name"
    t.string "lifecycle", default: "live"
    t.index ["account_id"], name: "index_three_sixty_learning_custom_fields_on_account_id"
    t.index ["lms_id", "account_id"], name: "index_360_custom_fields_on_lms_id_and_account_id", unique: true
    t.index ["lms_name", "account_id"], name: "index_three_sixty_learning_custom_fields_on_name_and_account_id", unique: true
  end

  create_table "three_sixty_learning_group_items", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.bigint "group_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_three_sixty_learning_group_items_on_account_id"
    t.index ["group_id"], name: "index_three_sixty_learning_group_items_on_group_id"
  end

  create_table "three_sixty_learning_groups", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lms_id"
    t.string "lifecycle", default: "live"
    t.string "lms_name"
    t.string "slug"
    t.index ["account_id"], name: "index_three_sixty_learning_groups_on_account_id"
    t.index ["lms_data"], name: "index_three_sixty_learning_groups_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_three_sixty_learning_groups_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_tsl_groups_on_slug_and_account_id", unique: true
  end

  create_table "three_sixty_learning_path_sessions", force: :cascade do |t|
    t.bigint "path_id", null: false
    t.bigint "account_id", null: false
    t.string "lms_id", null: false
    t.string "lms_name"
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "start_date", precision: nil
    t.datetime "end_date", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_three_sixty_learning_path_sessions_on_account_id"
    t.index ["lms_data"], name: "index_three_sixty_learning_path_sessions_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_360_path_sessions_on_lms_id_account_id", unique: true
    t.index ["path_id"], name: "index_three_sixty_learning_path_sessions_on_path_id"
    t.index ["slug", "account_id"], name: "index_tsl_path_sessions_on_slug_and_account_id", unique: true
  end

  create_table "three_sixty_learning_paths", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "lms_name"
    t.string "lms_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "author_id"
    t.jsonb "default_lms_image", default: "{}", null: false
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_three_sixty_learning_paths_on_account_id"
    t.index ["author_id"], name: "index_three_sixty_learning_paths_on_author_id"
    t.index ["lms_data"], name: "index_three_sixty_learning_paths_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_three_sixty_learning_paths_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_tsl_paths_on_slug_and_account_id", unique: true
  end

  create_table "three_sixty_learning_products_path_sessions", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "path_session_id", null: false
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_three_sixty_learning_products_path_sessions_on_account_id"
    t.index ["path_session_id"], name: "index_products_360_path_sessions_on_path_session_id"
    t.index ["product_id"], name: "index_three_sixty_learning_products_path_sessions_on_product_id"
  end

  create_table "three_sixty_learning_products_sessions", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.bigint "session_id", null: false
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_three_sixty_learning_products_sessions_on_account_id"
    t.index ["product_id"], name: "index_three_sixty_learning_products_sessions_on_product_id"
    t.index ["session_id"], name: "index_products_360_sessions_on_session_id"
  end

  create_table "three_sixty_learning_programs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.bigint "author_id"
    t.bigint "account_id", null: false
    t.jsonb "default_lms_image", default: "{}", null: false
    t.string "lms_name"
    t.string "lms_id", null: false
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_three_sixty_learning_programs_on_account_id"
    t.index ["author_id"], name: "index_three_sixty_learning_programs_on_author_id"
    t.index ["lms_data"], name: "index_three_sixty_learning_programs_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_three_sixty_learning_programs_on_lms_id_and_account_id", unique: true
    t.index ["slug", "account_id"], name: "index_tsl_programs_on_slug_and_account_id", unique: true
  end

  create_table "three_sixty_learning_sessions", force: :cascade do |t|
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "program_id", null: false
    t.bigint "account_id", null: false
    t.boolean "fully_booked", default: false, null: false
    t.integer "available_seats_count"
    t.string "lms_id", null: false
    t.datetime "start_date", precision: nil
    t.datetime "end_date", precision: nil
    t.string "lms_name"
    t.string "lifecycle", default: "live"
    t.string "slug"
    t.index ["account_id"], name: "index_three_sixty_learning_sessions_on_account_id"
    t.index ["fully_booked"], name: "index_three_sixty_learning_sessions_on_fully_booked"
    t.index ["lms_data"], name: "index_three_sixty_learning_sessions_on_lms_data", using: :gin
    t.index ["lms_id", "account_id"], name: "index_three_sixty_learning_sessions_on_lms_id_and_account_id", unique: true
    t.index ["program_id"], name: "index_three_sixty_learning_sessions_on_program_id"
    t.index ["slug", "account_id"], name: "index_tsl_sessions_on_slug_and_account_id", unique: true
  end

  create_table "three_sixty_learning_steps", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "path_id", null: false
    t.string "lms_id", null: false
    t.jsonb "lms_data", null: false
    t.integer "position", default: 0, null: false
    t.integer "duration_in_minutes"
    t.string "lms_name"
    t.string "lifecycle", default: "live"
    t.boolean "visible", default: true
    t.index ["account_id"], name: "index_three_sixty_learning_steps_on_account_id"
    t.index ["lms_id", "path_id"], name: "index_three_sixty_learning_steps_on_lms_id_and_path_id", unique: true
    t.index ["path_id"], name: "index_three_sixty_learning_steps_on_path_id"
  end

  create_table "tickets", force: :cascade do |t|
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "email", null: false
    t.string "message"
    t.string "status", default: "to_do"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.string "company_name"
    t.string "learners_count"
    t.text "themes_of_interest"
    t.string "phone_number"
    t.string "kind"
    t.string "contact_kind"
    t.string "contact_level"
    t.bigint "product_id"
    t.index ["account_id"], name: "index_tickets_on_account_id"
    t.index ["product_id"], name: "index_tickets_on_product_id"
    t.index ["user_id"], name: "index_tickets_on_user_id"
  end

  create_table "training_budget_transactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "organization_id", null: false
    t.bigint "payment_transaction_id"
    t.integer "total_cents", default: 0, null: false
    t.string "total_currency", default: "EUR", null: false
    t.index ["account_id"], name: "index_training_budget_transactions_on_account_id"
    t.index ["organization_id"], name: "index_training_budget_transactions_on_organization_id"
    t.index ["payment_transaction_id"], name: "index_training_budget_transactions_on_payment_transaction_id"
  end

  create_table "user_roles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["role_id"], name: "index_user_roles_on_role_id"
    t.index ["user_id", "role_id"], name: "index_user_roles_on_user_id_and_role_id", unique: true
    t.index ["user_id"], name: "index_user_roles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: ""
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at", precision: nil
    t.datetime "remember_created_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "stripe_live_customer_id"
    t.string "lms_id"
    t.string "invitation_token"
    t.datetime "invitation_created_at", precision: nil
    t.datetime "invitation_sent_at", precision: nil
    t.datetime "invitation_accepted_at", precision: nil
    t.integer "invitation_limit"
    t.string "invited_by_type"
    t.bigint "invited_by_id"
    t.integer "invitations_count", default: 0
    t.bigint "account_id", null: false
    t.string "lms_creation_status"
    t.string "lms_email"
    t.string "provider"
    t.string "uid"
    t.string "type", default: "Customer"
    t.bigint "organization_id"
    t.jsonb "lms_data", default: "{}", null: false
    t.string "title"
    t.string "stripe_test_customer_id"
    t.string "tax_number"
    t.jsonb "access_control_list", default: {"page"=>{"edit"=>true, "show"=>true, "index"=>true, "update"=>true}, "stat"=>{"index"=>true}, "sync"=>{"index"=>true}, "quote"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true}, "skill"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "author"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "entity"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "ticket"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "catalog"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "invoice"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true}, "manager"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "product"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "request"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "argument"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "category"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "customer"=>{"edit"=>true, "show"=>true, "index"=>true, "update"=>true}, "app_style"=>{"edit"=>true, "show"=>true, "index"=>true, "update"=>true}, "yunoo/path"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true}, "opportunity"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "testimonial"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "collaborator"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "organization"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true, "administer"=>true}, "payment_link"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true}, "registration"=>{"show"=>true, "index"=>true, "export"=>true}, "subscription"=>{"show"=>true, "index"=>true}, "yunoo/course"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true}, "global_config"=>{"edit"=>true, "show"=>true, "index"=>true, "update"=>true}, "billing_detail"=>{"edit"=>true, "show"=>true, "index"=>true, "update"=>true}, "catalogs_product"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "organizations_user"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "organization_credit"=>{"new"=>true, "show"=>true, "index"=>true, "create"=>true}, "payment_transaction"=>{"edit"=>true, "show"=>true, "index"=>true, "export"=>true}, "registration_request"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true}, "rise_up/custom_header"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "frequently_asked_question"=>{"new"=>true, "edit"=>true, "show"=>true, "index"=>true, "create"=>true, "update"=>true, "destroy"=>true}, "training_budget_transaction"=>{"new"=>true, "show"=>true, "index"=>true, "create"=>true}}
    t.jsonb "stripe_data", default: {}
    t.integer "onboarding_tour_current_step", default: 0
    t.boolean "onboarding_tour_completed", default: false, null: false
    t.string "paystack_live_customer_id"
    t.string "paystack_test_customer_id"
    t.datetime "lms_suspension_date"
    t.string "username", null: false
    t.string "preferred_language"
    t.index "lower((email)::text), account_id", name: "uniq_non_collab_email_per_account", unique: true, where: "(((type)::text <> 'Collaborator'::text) AND (email IS NOT NULL) AND ((email)::text <> ''::text))"
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["invitation_token"], name: "index_users_on_invitation_token", unique: true
    t.index ["invited_by_id"], name: "index_users_on_invited_by_id"
    t.index ["invited_by_type", "invited_by_id"], name: "index_users_on_invited_by_type_and_invited_by_id"
    t.index ["lms_id", "account_id"], name: "index_users_on_lms_id_and_account_id", unique: true
    t.index ["organization_id"], name: "index_users_on_organization_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username", "account_id"], name: "index_users_on_username_and_account_id", unique: true
  end

  create_table "yunoo_courses", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "identifier", null: false
    t.integer "duration_in_minutes"
    t.index ["account_id"], name: "index_yunoo_courses_on_account_id"
    t.index ["identifier", "account_id"], name: "index_courses_on_identifier_and_account_id", unique: true
  end

  create_table "yunoo_custom_field_definitions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "entity_type", null: false
    t.string "field_type", null: false
    t.string "name", null: false
    t.boolean "required", default: false, null: false
    t.boolean "unique", default: false, null: false
    t.index ["account_id"], name: "index_yunoo_custom_field_definitions_on_account_id"
    t.index ["required"], name: "index_yunoo_custom_field_definitions_on_required"
    t.index ["unique"], name: "index_yunoo_custom_field_definitions_on_unique"
  end

  create_table "yunoo_custom_field_values", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "custom_field_definition_id", null: false
    t.string "entity_type", null: false
    t.bigint "entity_id", null: false
    t.text "value"
    t.index ["account_id"], name: "index_yunoo_custom_field_values_on_account_id"
    t.index ["custom_field_definition_id"], name: "index_ycfd_on_ycfd_id"
    t.index ["entity_type", "entity_id"], name: "index_ycfv_on_entity_id"
  end

  create_table "yunoo_paths", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "identifier", null: false
    t.index ["account_id"], name: "index_yunoo_paths_on_account_id"
    t.index ["identifier", "account_id"], name: "index_paths_on_identifier_and_account_id", unique: true
  end

  create_table "yunoo_paths_steps", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "position"
    t.bigint "yunoo_path_id", null: false
    t.string "step_type", null: false
    t.bigint "step_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_yunoo_paths_steps_on_account_id"
    t.index ["step_type", "step_id"], name: "index_yunoo_paths_steps_on_step"
    t.index ["yunoo_path_id"], name: "index_yunoo_paths_steps_on_yunoo_path_id"
  end

  add_foreign_key "access_histories", "accounts"
  add_foreign_key "access_histories", "forced_revocation_links"
  add_foreign_key "access_histories", "registrations"
  add_foreign_key "access_histories", "stripe_events"
  add_foreign_key "accounts_currencies", "accounts"
  add_foreign_key "accounts_currencies", "currencies"
  add_foreign_key "accounts_languages", "accounts"
  add_foreign_key "accounts_languages", "languages"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "app_options_subscriptions", "accounts"
  add_foreign_key "app_options_subscriptions", "app_options"
  add_foreign_key "app_styles", "accounts"
  add_foreign_key "application_fee_refunds", "payment_transactions"
  add_foreign_key "arguments", "accounts"
  add_foreign_key "authors", "accounts"
  add_foreign_key "authors_authorables", "authors"
  add_foreign_key "billing_details", "accounts"
  add_foreign_key "canvas_instructure_courses", "accounts"
  add_foreign_key "canvas_instructure_modules", "accounts"
  add_foreign_key "canvas_instructure_modules", "canvas_instructure_courses", column: "course_id"
  add_foreign_key "canvas_instructure_products_sections", "accounts"
  add_foreign_key "canvas_instructure_products_sections", "canvas_instructure_sections", column: "section_id"
  add_foreign_key "canvas_instructure_products_sections", "products"
  add_foreign_key "canvas_instructure_sections", "accounts"
  add_foreign_key "canvas_instructure_sections", "canvas_instructure_courses", column: "course_id"
  add_foreign_key "catalogs", "accounts"
  add_foreign_key "categories", "accounts"
  add_foreign_key "categories_products", "accounts"
  add_foreign_key "categories_products", "categories"
  add_foreign_key "categories_products", "products"
  add_foreign_key "editable_fields", "accounts"
  add_foreign_key "editable_fields", "pages"
  add_foreign_key "entities", "accounts"
  add_foreign_key "entities", "rise_up_partners"
  add_foreign_key "entities_products", "accounts"
  add_foreign_key "forced_revocation_links", "accounts"
  add_foreign_key "forced_revocation_links", "organizations"
  add_foreign_key "forced_revocation_links", "products"
  add_foreign_key "forced_revocation_links", "subscriptions"
  add_foreign_key "frequently_asked_questions", "accounts"
  add_foreign_key "frequently_asked_questions_products", "accounts"
  add_foreign_key "frequently_asked_questions_products", "frequently_asked_questions"
  add_foreign_key "frequently_asked_questions_products", "products"
  add_foreign_key "global_configs", "accounts"
  add_foreign_key "import_jobs", "organizations"
  add_foreign_key "import_jobs", "users"
  add_foreign_key "invoices", "accounts"
  add_foreign_key "invoices", "payment_transactions"
  add_foreign_key "invoices", "users"
  add_foreign_key "languages_products", "languages"
  add_foreign_key "languages_products", "products"
  add_foreign_key "learning_items_payment_links", "payment_links"
  add_foreign_key "learning_items_skills", "accounts"
  add_foreign_key "learning_items_skills", "skills"
  add_foreign_key "line_items", "products"
  add_foreign_key "moodle_courses", "accounts"
  add_foreign_key "moodle_groups", "accounts"
  add_foreign_key "moodle_modules", "accounts"
  add_foreign_key "moodle_modules", "moodle_sections", column: "section_id"
  add_foreign_key "moodle_sections", "accounts"
  add_foreign_key "moodle_sections", "moodle_courses", column: "course_id"
  add_foreign_key "moodle_tenants", "accounts"
  add_foreign_key "opportunities", "accounts"
  add_foreign_key "opportunities", "users"
  add_foreign_key "organization_credits", "invoices"
  add_foreign_key "organization_credits", "payment_transactions"
  add_foreign_key "organization_credits", "stripe_events", column: "cancelation_event_id"
  add_foreign_key "organization_credits", "subscriptions"
  add_foreign_key "organizations", "catalogs", on_delete: :nullify
  add_foreign_key "organizations_users", "accounts"
  add_foreign_key "payment_links", "accounts"
  add_foreign_key "payment_links", "organizations"
  add_foreign_key "payment_links", "registration_requests"
  add_foreign_key "payment_links", "users"
  add_foreign_key "payment_links_products", "accounts"
  add_foreign_key "payment_links_products", "payment_links"
  add_foreign_key "payment_links_products", "products"
  add_foreign_key "payment_transactions", "accounts"
  add_foreign_key "payment_transactions", "organizations"
  add_foreign_key "payment_transactions", "payment_links"
  add_foreign_key "payment_transactions", "paystack_events"
  add_foreign_key "payment_transactions", "shops"
  add_foreign_key "payment_transactions", "stripe_events"
  add_foreign_key "payment_transactions", "users"
  add_foreign_key "paystack_events", "accounts"
  add_foreign_key "paystack_events", "invoices"
  add_foreign_key "paystack_events", "registrations"
  add_foreign_key "paystack_events", "subscriptions"
  add_foreign_key "products", "authors"
  add_foreign_key "products_skills", "products"
  add_foreign_key "products_skills", "skills"
  add_foreign_key "products_testimonials", "accounts"
  add_foreign_key "products_testimonials", "products"
  add_foreign_key "products_testimonials", "testimonials"
  add_foreign_key "quotes", "accounts"
  add_foreign_key "quotes", "users"
  add_foreign_key "refunds", "accounts"
  add_foreign_key "refunds", "payment_transactions"
  add_foreign_key "refunds", "products"
  add_foreign_key "refunds", "users"
  add_foreign_key "registration_requests", "accounts"
  add_foreign_key "registration_requests", "organizations"
  add_foreign_key "registration_requests", "users"
  add_foreign_key "registrations", "accounts"
  add_foreign_key "registrations", "invoices"
  add_foreign_key "registrations", "payment_transactions"
  add_foreign_key "registrations", "products"
  add_foreign_key "registrations", "registration_requests"
  add_foreign_key "registrations", "subscriptions"
  add_foreign_key "registrations", "users"
  add_foreign_key "rise_up_custom_fields", "accounts"
  add_foreign_key "rise_up_custom_headers", "accounts"
  add_foreign_key "rise_up_custom_headers", "rise_up_custom_headers", column: "parent_id", on_delete: :nullify
  add_foreign_key "rise_up_group_items", "accounts"
  add_foreign_key "rise_up_group_items", "rise_up_groups", column: "group_id"
  add_foreign_key "rise_up_groups", "accounts"
  add_foreign_key "rise_up_modules", "accounts"
  add_foreign_key "rise_up_modules", "rise_up_trainings"
  add_foreign_key "rise_up_partners", "accounts"
  add_foreign_key "rise_up_products_session_groups", "accounts"
  add_foreign_key "rise_up_products_session_groups", "products"
  add_foreign_key "rise_up_products_session_groups", "rise_up_session_groups"
  add_foreign_key "rise_up_products_sessions", "accounts"
  add_foreign_key "rise_up_products_sessions", "products"
  add_foreign_key "rise_up_products_sessions", "rise_up_sessions"
  add_foreign_key "rise_up_session_groups", "accounts"
  add_foreign_key "rise_up_session_groups", "rise_up_trainings"
  add_foreign_key "rise_up_sessions", "accounts"
  add_foreign_key "rise_up_sessions", "rise_up_trainings"
  add_foreign_key "rise_up_sessions_session_groups", "rise_up_session_groups"
  add_foreign_key "rise_up_sessions_session_groups", "rise_up_sessions"
  add_foreign_key "rise_up_training_paths", "accounts"
  add_foreign_key "rise_up_trainings", "accounts"
  add_foreign_key "shops", "accounts"
  add_foreign_key "skills", "accounts"
  add_foreign_key "stripe_events", "accounts"
  add_foreign_key "stripe_events", "invoices"
  add_foreign_key "stripe_events", "registrations"
  add_foreign_key "stripe_events", "subscriptions"
  add_foreign_key "subscriptions", "accounts"
  add_foreign_key "subscriptions", "payment_transactions"
  add_foreign_key "subscriptions", "quotes"
  add_foreign_key "subscriptions", "users"
  add_foreign_key "testimonials", "accounts"
  add_foreign_key "three_sixty_learning_courses_programs", "accounts"
  add_foreign_key "three_sixty_learning_courses_programs", "three_sixty_learning_courses", column: "course_id"
  add_foreign_key "three_sixty_learning_courses_programs", "three_sixty_learning_programs", column: "program_id"
  add_foreign_key "three_sixty_learning_group_items", "accounts"
  add_foreign_key "three_sixty_learning_group_items", "three_sixty_learning_groups", column: "group_id"
  add_foreign_key "three_sixty_learning_groups", "accounts"
  add_foreign_key "three_sixty_learning_path_sessions", "accounts"
  add_foreign_key "three_sixty_learning_path_sessions", "three_sixty_learning_paths", column: "path_id"
  add_foreign_key "three_sixty_learning_paths", "accounts"
  add_foreign_key "three_sixty_learning_products_path_sessions", "accounts"
  add_foreign_key "three_sixty_learning_products_path_sessions", "products"
  add_foreign_key "three_sixty_learning_products_sessions", "accounts"
  add_foreign_key "three_sixty_learning_products_sessions", "products"
  add_foreign_key "three_sixty_learning_products_sessions", "three_sixty_learning_sessions", column: "session_id"
  add_foreign_key "three_sixty_learning_programs", "accounts"
  add_foreign_key "three_sixty_learning_programs", "authors"
  add_foreign_key "three_sixty_learning_sessions", "accounts"
  add_foreign_key "three_sixty_learning_sessions", "three_sixty_learning_programs", column: "program_id"
  add_foreign_key "three_sixty_learning_steps", "accounts"
  add_foreign_key "three_sixty_learning_steps", "three_sixty_learning_paths", column: "path_id"
  add_foreign_key "tickets", "products"
  add_foreign_key "tickets", "users"
  add_foreign_key "training_budget_transactions", "accounts"
  add_foreign_key "training_budget_transactions", "payment_transactions"
  add_foreign_key "user_roles", "roles"
  add_foreign_key "user_roles", "users"
  add_foreign_key "yunoo_courses", "accounts"
  add_foreign_key "yunoo_custom_field_values", "yunoo_custom_field_definitions", column: "custom_field_definition_id"
  add_foreign_key "yunoo_paths", "accounts"
  add_foreign_key "yunoo_paths_steps", "accounts"
  add_foreign_key "yunoo_paths_steps", "yunoo_paths"
end
