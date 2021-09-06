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

ActiveRecord::Schema.define(version: 2021_09_06_100026) do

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
    t.string "stripe_payment_mode", default: "test"
    t.string "stripe_account_mode", default: "live"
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
    t.boolean "email_recipient", default: false
    t.index ["account_id"], name: "index_administrators_on_account_id"
    t.index ["email"], name: "index_administrators_on_email", unique: true
    t.index ["invitation_token"], name: "index_administrators_on_invitation_token", unique: true
    t.index ["invited_by_id"], name: "index_administrators_on_invited_by_id"
    t.index ["invited_by_type", "invited_by_id"], name: "index_administrators_on_invited_by_type_and_invited_by_id"
    t.index ["reset_password_token"], name: "index_administrators_on_reset_password_token", unique: true
  end

  create_table "app_options", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "price_cents", default: 0, null: false
    t.string "price_currency", default: "EUR", null: false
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
    t.string "btn_primary_background_color", default: "#4437C8"
    t.string "btn_primary_text_color", default: "#FFFAFC"
    t.string "base_text_color", default: "#140027"
    t.string "callback_modal_background", default: "#0575e6"
    t.string "background_gradient_start", default: "#0575E6"
    t.string "background_gradient_end", default: "#021B79"
    t.string "font_href", default: "https://fonts.googleapis.com/css2?family=Raleway:wght@200;300;400;500;700;800;900&display=swap"
    t.string "font_css_rule", default: "'Raleway', sans-serif;"
    t.bigint "account_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "btn_secondary_background_color", default: "#140027"
    t.string "btn_secondary_text_color", default: "#FFFAFC"
    t.string "text_color_on_gradient", default: "#FFFAFC"
    t.string "tag_background_color", default: "#FFD029"
    t.string "tag_text_color", default: "#140027"
    t.string "btn_tertiary_background_color", default: "#E61C1A"
    t.string "btn_tertiary_text_color", default: "#FFFFFF"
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
    t.boolean "featured", default: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_authors_on_account_id"
  end

  create_table "courses", force: :cascade do |t|
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["lms_data"], name: "index_courses_on_lms_data", using: :gin
  end

  create_table "courses_programs", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.bigint "program_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "position"
    t.string "yunoo_title"
    t.string "preview_video_url"
    t.index ["course_id"], name: "index_courses_programs_on_course_id"
    t.index ["program_id"], name: "index_courses_programs_on_program_id"
  end

  create_table "credit_requests", force: :cascade do |t|
    t.integer "amount"
    t.string "status"
    t.bigint "program_id", null: false
    t.index ["program_id"], name: "index_credit_requests_on_program_id"
  end

  create_table "credits", force: :cascade do |t|
    t.integer "quantity"
    t.string "item_type"
    t.integer "item_id"
    t.bigint "account_id", null: false
    t.bigint "partner_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "status", default: "valid"
    t.date "expiry_date"
    t.bigint "employee_id"
    t.bigint "user_id"
    t.index ["account_id"], name: "index_credits_on_account_id"
    t.index ["employee_id"], name: "index_credits_on_employee_id"
    t.index ["partner_id"], name: "index_credits_on_partner_id"
    t.index ["user_id"], name: "index_credits_on_user_id"
  end

  create_table "editable_fields", force: :cascade do |t|
    t.string "label"
    t.string "kind"
    t.text "value"
    t.bigint "page_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.index ["account_id"], name: "index_editable_fields_on_account_id"
    t.index ["page_id"], name: "index_editable_fields_on_page_id"
  end

  create_table "employee_program_requests", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "program_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "status", default: "pending"
    t.text "details"
    t.text "partner_comment"
    t.text "employee_comment"
    t.bigint "user_id"
    t.bigint "partner_id"
    t.index ["account_id"], name: "index_employee_program_requests_on_account_id"
    t.index ["partner_id"], name: "index_employee_program_requests_on_partner_id"
    t.index ["program_id"], name: "index_employee_program_requests_on_program_id"
    t.index ["user_id"], name: "index_employee_program_requests_on_user_id"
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

  create_table "group_items", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "item_type"
    t.integer "item_id"
    t.bigint "group_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_group_items_on_account_id"
    t.index ["group_id"], name: "index_group_items_on_group_id"
  end

  create_table "groups", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_groups_on_account_id"
    t.index ["lms_data"], name: "index_groups_on_lms_data", using: :gin
  end

  create_table "groups_partners", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "group_id", null: false
    t.bigint "partner_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_groups_partners_on_account_id"
    t.index ["group_id"], name: "index_groups_partners_on_group_id"
    t.index ["partner_id"], name: "index_groups_partners_on_partner_id"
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

  create_table "partners", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "account_id"
    t.string "name"
    t.datetime "invitation_created_at"
    t.string "applicable_currency", default: "EUR"
    t.string "lms_email"
    t.index ["account_id"], name: "index_partners_on_account_id"
    t.index ["email"], name: "index_partners_on_email", unique: true
  end

  create_table "partners_items", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "item_type"
    t.integer "item_id"
    t.bigint "partner_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_partners_items_on_account_id"
    t.index ["partner_id"], name: "index_partners_items_on_partner_id"
  end

  create_table "partners_price_list_items", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "partner_id", null: false
    t.bigint "price_list_item_id", null: false
    t.index ["account_id"], name: "index_partners_price_list_items_on_account_id"
    t.index ["partner_id"], name: "index_partners_price_list_items_on_partner_id"
    t.index ["price_list_item_id"], name: "index_partners_price_list_items_on_price_list_item_id"
  end

  create_table "payment_transactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "shop_id", null: false
    t.jsonb "stripe_payment_intent", default: "{}", null: false
    t.jsonb "stripe_checkout_session", default: "{}", null: false
    t.integer "application_fee_amount"
    t.integer "amount"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_payment_transactions_on_account_id"
    t.index ["shop_id"], name: "index_payment_transactions_on_shop_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "price_cents", default: 0, null: false
    t.string "price_currency", default: "EUR", null: false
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

  create_table "price_list_items", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "floor_credit_count"
    t.integer "ceiling_credit_count"
    t.integer "applicable_price"
    t.index ["account_id"], name: "index_price_list_items_on_account_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "item_type"
    t.integer "item_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "deprecated", default: false
    t.boolean "free", default: false
    t.bigint "account_id"
    t.integer "price_cents", default: 0, null: false
    t.index ["account_id"], name: "index_products_on_account_id"
  end

  create_table "programs", force: :cascade do |t|
    t.string "yunoo_title"
    t.string "headline"
    t.text "description"
    t.integer "duration_in_hours"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "featured"
    t.jsonb "lms_data", default: "{}", null: false
    t.bigint "author_id"
    t.text "goals"
    t.string "publication_status", default: "draft"
    t.date "upcoming_date"
    t.string "session_subscription_mode", default: "sliding"
    t.integer "program_recommandation_id"
    t.bigint "account_id"
    t.string "default_lms_image_url"
    t.jsonb "default_lms_image", default: "{}", null: false
    t.boolean "b2b"
    t.integer "b2b_credit_value"
    t.string "lms_title"
    t.index ["account_id"], name: "index_programs_on_account_id"
    t.index ["author_id"], name: "index_programs_on_author_id"
    t.index ["lms_data"], name: "index_programs_on_lms_data", using: :gin
    t.index ["program_recommandation_id"], name: "index_programs_on_program_recommandation_id"
  end

  create_table "programs_skills", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "program_id", null: false
    t.bigint "skill_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["account_id"], name: "index_programs_skills_on_account_id"
    t.index ["program_id"], name: "index_programs_skills_on_program_id"
    t.index ["skill_id"], name: "index_programs_skills_on_skill_id"
  end

  create_table "registrations", force: :cascade do |t|
    t.datetime "closed_at"
    t.bigint "session_id"
    t.bigint "account_id"
    t.bigint "employee_program_request_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.bigint "user_id"
    t.index ["account_id"], name: "index_registrations_on_account_id"
    t.index ["employee_program_request_id"], name: "index_registrations_on_employee_program_request_id"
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

  create_table "shops", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "currency"
    t.integer "current_month_revenue", default: 0
    t.integer "total_revenue", default: 0
    t.jsonb "payment_config", default: {"fixed_fee"=>0.0, "first_tier_percentage"=>7.5, "third_tier_percentage"=>3.5, "second_tier_percentage"=>5.0, "low_monthly_revenue_limit"=>100000, "high_monthly_revenue_limit"=>1000000}, null: false
    t.string "locale"
    t.boolean "default", default: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "total_application_fee_amount", default: 0
    t.index ["account_id"], name: "index_shops_on_account_id"
  end

  create_table "skills", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "lms_data", default: "{}", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "yunoo_name"
    t.index ["account_id"], name: "index_skills_on_account_id"
    t.index ["lms_data"], name: "index_skills_on_lms_data", using: :gin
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

  create_table "super_admins", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["email"], name: "index_super_admins_on_email", unique: true
    t.index ["reset_password_token"], name: "index_super_admins_on_reset_password_token", unique: true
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
    t.string "status", default: "to_do"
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
    t.string "first_name"
    t.string "last_name"
    t.string "stripe_id"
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
    t.string "lms_email"
    t.string "role", default: "customer"
    t.bigint "partner_id"
    t.string "phone_number"
    t.text "description"
    t.string "provider"
    t.string "uid"
    t.string "type", default: "Customer"
    t.boolean "email_recipient", default: false
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email", "account_id"], name: "index_users_on_email_and_account_id", unique: true
    t.index ["invitation_token"], name: "index_users_on_invitation_token", unique: true
    t.index ["invited_by_id"], name: "index_users_on_invited_by_id"
    t.index ["invited_by_type", "invited_by_id"], name: "index_users_on_invited_by_type_and_invited_by_id"
    t.index ["partner_id"], name: "index_users_on_partner_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "app_options_subscriptions", "accounts"
  add_foreign_key "app_options_subscriptions", "app_options"
  add_foreign_key "app_styles", "accounts"
  add_foreign_key "courses_programs", "courses"
  add_foreign_key "courses_programs", "programs"
  add_foreign_key "credit_requests", "programs"
  add_foreign_key "credits", "accounts"
  add_foreign_key "credits", "partners"
  add_foreign_key "editable_fields", "pages"
  add_foreign_key "employee_program_requests", "accounts"
  add_foreign_key "employee_program_requests", "programs"
  add_foreign_key "group_items", "accounts"
  add_foreign_key "group_items", "groups"
  add_foreign_key "groups", "accounts"
  add_foreign_key "groups_partners", "accounts"
  add_foreign_key "groups_partners", "groups"
  add_foreign_key "groups_partners", "partners"
  add_foreign_key "partners_items", "accounts"
  add_foreign_key "partners_items", "partners"
  add_foreign_key "partners_price_list_items", "accounts"
  add_foreign_key "partners_price_list_items", "partners"
  add_foreign_key "partners_price_list_items", "price_list_items"
  add_foreign_key "payment_transactions", "accounts"
  add_foreign_key "payment_transactions", "shops"
  add_foreign_key "plans_subscriptions", "accounts"
  add_foreign_key "plans_subscriptions", "plans"
  add_foreign_key "price_list_items", "accounts"
  add_foreign_key "programs_skills", "accounts"
  add_foreign_key "programs_skills", "programs"
  add_foreign_key "programs_skills", "skills"
  add_foreign_key "shops", "accounts"
  add_foreign_key "skills", "accounts"
  add_foreign_key "taggings", "tags"
  add_foreign_key "tickets", "programs"
  add_foreign_key "tickets", "users"
end
