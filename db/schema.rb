# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `rails
# db:schema:load`. When creating a new database, `rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2021_04_30_065535) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "accounts", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "subdomain"
    t.integer "account_owner_id"
    t.string "email"
    t.string "domain", default: "lvh.me"
    t.string "status", default: "created"
    t.integer "total_revenue", default: 0
    t.integer "current_month_revenue", default: 0
    t.index ["account_owner_id"], name: "index_accounts_on_account_owner_id"
    t.index ["subdomain", "domain"], name: "index_accounts_on_subdomain_and_domain", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.bigint "byte_size", null: false
    t.string "checksum", null: false
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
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
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "country"
    t.index ["user_id"], name: "index_addresses_on_user_id"
  end

  create_table "administrators", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "invitation_token"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.datetime "invitation_accepted_at"
    t.integer "invitation_limit"
    t.string "invited_by_type"
    t.bigint "invited_by_id"
    t.integer "invitations_count", default: 0
    t.bigint "account_id"
    t.string "first_name"
    t.string "last_name"
    t.index ["account_id"], name: "index_administrators_on_account_id"
    t.index ["email"], name: "index_administrators_on_email", unique: true
    t.index ["invitation_token"], name: "index_administrators_on_invitation_token", unique: true
    t.index ["invited_by_id"], name: "index_administrators_on_invited_by_id"
    t.index ["invited_by_type", "invited_by_id"], name: "index_administrators_on_invited_by_type_and_invited_by_id"
    t.index ["reset_password_token"], name: "index_administrators_on_reset_password_token", unique: true
  end

  create_table "app_options", force: :cascade do |t|
    t.string "name"
    t.integer "price_in_cents"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "app_options_subscriptions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "app_option_id", null: false
    t.string "status", default: "active"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_app_options_subscriptions_on_account_id"
    t.index ["app_option_id"], name: "index_app_options_subscriptions_on_app_option_id"
  end

  create_table "app_styles", force: :cascade do |t|
    t.string "btn_primary_background_color"
    t.string "btn_primary_text_color"
    t.string "base_text_color"
    t.string "brand_color"
    t.string "background_gradient_start"
    t.string "background_gradient_end"
    t.string "font_href"
    t.string "font_css_rule"
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "btn_secondary_background_color"
    t.string "btn_secondary_text_color"
    t.index ["account_id"], name: "index_app_styles_on_account_id"
  end

  create_table "arguments", force: :cascade do |t|
    t.string "description"
    t.string "icon"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_arguments_on_account_id"
  end

  create_table "arguments_programs", id: false, force: :cascade do |t|
    t.bigint "argument_id", null: false
    t.bigint "program_id", null: false
    t.index ["argument_id", "program_id"], name: "index_arguments_programs_on_argument_id_and_program_id"
  end

  create_table "arguments_sessions", id: false, force: :cascade do |t|
    t.bigint "argument_id", null: false
    t.bigint "session_id", null: false
    t.index ["argument_id", "session_id"], name: "index_arguments_sessions_on_argument_id_and_session_id"
  end

  create_table "authors", force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.string "headline"
    t.text "bio"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "email", default: "pedagogie@yunoo.com"
    t.boolean "scientific_committee", default: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_authors_on_account_id"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "subtitle"
    t.text "long_description"
    t.text "home_description"
    t.integer "position"
    t.bigint "account_id"
    t.index ["account_id"], name: "index_categories_on_account_id"
  end

  create_table "editable_fields", force: :cascade do |t|
    t.string "label"
    t.string "kind"
    t.text "value"
    t.bigint "page_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.string "link_text"
    t.string "link_href"
    t.string "method"
    t.index ["account_id"], name: "index_editable_fields_on_account_id"
    t.index ["page_id"], name: "index_editable_fields_on_page_id"
  end

  create_table "faq_items", force: :cascade do |t|
    t.string "question"
    t.text "answer"
    t.integer "position"
    t.bigint "account_id"
    t.index ["account_id"], name: "index_faq_items_on_account_id"
  end

  create_table "flipper_features", force: :cascade do |t|
    t.string "key", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", force: :cascade do |t|
    t.string "feature_key", null: false
    t.string "key", null: false
    t.string "value"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true
  end

  create_table "global_configs", force: :cascade do |t|
    t.bigint "account_id"
    t.jsonb "stripe_account", default: "{}", null: false
    t.jsonb "stripe_account_link", default: "{}", null: false
    t.text "learning_api_key_ciphertext"
    t.text "learning_company_id_ciphertext"
    t.text "learning_sso_secret_ciphertext"
    t.string "lms_base_url"
    t.index ["account_id"], name: "index_global_configs_on_account_id"
    t.index ["stripe_account"], name: "index_global_configs_on_stripe_account", using: :gin
    t.index ["stripe_account_link"], name: "index_global_configs_on_stripe_account_link", using: :gin
  end

  create_table "groups", force: :cascade do |t|
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["lms_data"], name: "index_groups_on_lms_data", using: :gin
  end

  create_table "invoices", force: :cascade do |t|
    t.string "sellsy_doc_id"
    t.string "sellsy_pdf_link"
    t.bigint "user_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "legal_notice_acceptances", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["user_id"], name: "index_legal_notice_acceptances_on_user_id"
  end

  create_table "opportunities", force: :cascade do |t|
    t.string "sellsy_opportunity_id"
    t.string "linkedtype"
    t.string "linkedid"
    t.string "ident"
    t.string "sourceid"
    t.string "due_date"
    t.string "name"
    t.string "potential"
    t.string "funnelid"
    t.string "stepid"
    t.string "proba"
    t.string "brief"
    t.string "sticky_notestaffs"
    t.string "contacts"
    t.string "prospectable_type"
    t.integer "prospectable_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "staffs"
  end

  create_table "pages", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.string "kind"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_pages_on_account_id"
  end

  create_table "plans", force: :cascade do |t|
    t.integer "price_in_cents"
    t.string "name"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "plans_subscriptions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "plan_id", null: false
    t.string "gcl_mandate_id"
    t.string "gcl_subscription_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.jsonb "gcl_links", default: {}
    t.string "status", default: "active"
    t.index ["account_id"], name: "index_plans_subscriptions_on_account_id"
    t.index ["plan_id"], name: "index_plans_subscriptions_on_plan_id"
  end

  create_table "prices", force: :cascade do |t|
    t.jsonb "stripe_data", default: "{}", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "product_id", null: false
    t.index ["product_id"], name: "index_prices_on_product_id"
    t.index ["stripe_data"], name: "index_prices_on_stripe_data", using: :gin
  end

  create_table "products", force: :cascade do |t|
    t.string "item_type"
    t.integer "item_id"
    t.integer "price_in_cents"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "deprecated", default: false
    t.string "sellsy_catalog_item_id"
    t.jsonb "stripe_data", default: "{}", null: false
    t.boolean "free", default: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_products_on_account_id"
  end

  create_table "programs", force: :cascade do |t|
    t.string "title"
    t.string "headline"
    t.text "description"
    t.integer "duration_in_hours"
    t.bigint "category_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "featured"
    t.jsonb "lms_data", default: "{}", null: false
    t.bigint "author_id"
    t.string "dpc_number"
    t.integer "position"
    t.text "goals"
    t.bigint "group_id"
    t.string "publication_status", default: "draft"
    t.date "upcoming_date"
    t.string "session_subscription_mode", default: "auto"
    t.integer "program_recommandation_id"
    t.bigint "account_id"
    t.index ["account_id"], name: "index_programs_on_account_id"
    t.index ["author_id"], name: "index_programs_on_author_id"
    t.index ["category_id"], name: "index_programs_on_category_id"
    t.index ["group_id"], name: "index_programs_on_group_id"
    t.index ["lms_data"], name: "index_programs_on_lms_data", using: :gin
    t.index ["program_recommandation_id"], name: "index_programs_on_program_recommandation_id"
  end

  create_table "prospects", force: :cascade do |t|
    t.string "sellsy_prospect_id"
    t.string "third_name"
    t.string "third_type"
    t.string "contact_name"
    t.string "contact_forename"
    t.string "contact_email"
    t.string "contact_mobile"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "third_email"
  end

  create_table "registrations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "closed_at"
    t.bigint "session_id"
    t.bigint "account_id"
    t.index ["account_id"], name: "index_registrations_on_account_id"
    t.index ["session_id"], name: "index_registrations_on_session_id"
    t.index ["user_id"], name: "index_registrations_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "program_id"
    t.bigint "account_id"
    t.index ["account_id"], name: "index_sessions_on_account_id"
    t.index ["lms_data"], name: "index_sessions_on_lms_data", using: :gin
    t.index ["program_id"], name: "index_sessions_on_program_id"
  end

  create_table "stripe_events", force: :cascade do |t|
    t.string "stripe_event_id"
    t.datetime "processed_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.jsonb "data", default: "{}", null: false
    t.index ["account_id"], name: "index_stripe_events_on_account_id"
    t.index ["data"], name: "index_stripe_events_on_data", using: :gin
  end

  create_table "taggings", id: :serial, force: :cascade do |t|
    t.integer "tag_id"
    t.string "taggable_type"
    t.integer "taggable_id"
    t.string "tagger_type"
    t.integer "tagger_id"
    t.string "context", limit: 128
    t.datetime "created_at"
    t.index ["context"], name: "index_taggings_on_context"
    t.index ["tag_id", "taggable_id", "taggable_type", "context", "tagger_id", "tagger_type"], name: "taggings_idx", unique: true
    t.index ["tag_id"], name: "index_taggings_on_tag_id"
    t.index ["taggable_id", "taggable_type", "context"], name: "taggings_taggable_context_idx"
    t.index ["taggable_id", "taggable_type", "tagger_id", "context"], name: "taggings_idy"
    t.index ["taggable_id"], name: "index_taggings_on_taggable_id"
    t.index ["taggable_type"], name: "index_taggings_on_taggable_type"
    t.index ["tagger_id", "tagger_type"], name: "index_taggings_on_tagger_id_and_tagger_type"
    t.index ["tagger_id"], name: "index_taggings_on_tagger_id"
  end

  create_table "tags", id: :serial, force: :cascade do |t|
    t.string "name"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "taggings_count", default: 0
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "tickets", force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.string "email"
    t.string "message"
    t.string "phone_number"
    t.string "status", default: "to_do"
    t.string "required_expertise"
    t.string "company_name"
    t.bigint "user_id"
    t.bigint "program_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_tickets_on_account_id"
    t.index ["program_id"], name: "index_tickets_on_program_id"
    t.index ["user_id"], name: "index_tickets_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "admin", default: false
    t.string "first_name"
    t.string "last_name"
    t.string "stripe_id"
    t.string "sellsy_contact_id"
    t.string "sellsy_client_id"
    t.datetime "accepted_newsletter_at"
    t.string "learning_360_id"
    t.string "invitation_token"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.datetime "invitation_accepted_at"
    t.integer "invitation_limit"
    t.string "invited_by_type"
    t.bigint "invited_by_id"
    t.integer "invitations_count", default: 0
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.bigint "account_id"
    t.string "learning_360_creation_status"
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["invitation_token"], name: "index_users_on_invitation_token", unique: true
    t.index ["invited_by_id"], name: "index_users_on_invited_by_id"
    t.index ["invited_by_type", "invited_by_id"], name: "index_users_on_invited_by_type_and_invited_by_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "addresses", "users"
  add_foreign_key "app_options_subscriptions", "accounts"
  add_foreign_key "app_options_subscriptions", "app_options"
  add_foreign_key "app_styles", "accounts"
  add_foreign_key "editable_fields", "pages"
  add_foreign_key "invoices", "users"
  add_foreign_key "legal_notice_acceptances", "users"
  add_foreign_key "plans_subscriptions", "accounts"
  add_foreign_key "plans_subscriptions", "plans"
  add_foreign_key "prices", "products"
  add_foreign_key "programs", "categories"
  add_foreign_key "registrations", "users"
  add_foreign_key "taggings", "tags"
  add_foreign_key "tickets", "programs"
  add_foreign_key "tickets", "users"
end
