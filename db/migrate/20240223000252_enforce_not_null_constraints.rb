class EnforceNotNullConstraints < ActiveRecord::Migration[7.0]
  def change
    # Yunoo::PathsStep
    change_column_null :yunoo_paths_steps, :step_id, false
    change_column_null :yunoo_paths_steps, :step_type, false

    # ThreeSixtyLearning::Step
    change_column_null :three_sixty_learning_steps, :lms_id, false

    # ThreeSixtyLearning::ProductsSession
    change_column_null :three_sixty_learning_products_sessions, :account_id, false
    change_column_null :three_sixty_learning_products_sessions, :product_id, false
    change_column_null :three_sixty_learning_products_sessions, :session_id, false

    # ThreeSixtyLearning::ProductsPathSession
    change_column_null :three_sixty_learning_products_path_sessions, :account_id, false
    change_column_null :three_sixty_learning_products_path_sessions, :product_id, false
    change_column_null :three_sixty_learning_products_path_sessions, :path_session_id, false

    # ThreeSixtyLearning::CoursesProgram
    change_column_null :three_sixty_learning_courses_programs, :account_id, false

    # RiseUp::SessionsSessionGroup
    change_column_null :rise_up_sessions_session_groups, :rise_up_session_group_id, false
    change_column_null :rise_up_sessions_session_groups, :rise_up_session_id, false
    change_column_null :rise_up_sessions_session_groups, :rise_up_session_id, false

    # RiseUp::ProductsSessionGroup
    change_column_null :rise_up_products_session_groups, :account_id, false
    change_column_null :rise_up_products_session_groups, :product_id, false
    change_column_null :rise_up_products_session_groups, :rise_up_session_group_id, false

    # Moodle::Section
    change_column_null :moodle_sections, :lms_data, false

    # MagicForms::FormResult
    change_column_null :magic_forms_form_results, :session_id, false
    change_column_null :magic_forms_form_results, :data, false

    # MagicForms::Form
    change_column_null :magic_forms_forms, :name, false

    # TrainingBudgetTransaction
    change_column_null :training_budget_transactions, :account_id, false
    change_column_null :training_budget_transactions, :organization_id, false

    # Subscription
    change_column_null :subscriptions, :payment_transaction_id, false
    change_column_null :subscriptions, :user_id, false

    # Quote
    change_column_null :quotes, :phone, false
    change_column_null :quotes, :billable_id, false
    change_column_null :quotes, :billable_type, false
    change_column_null :quotes, :user_id, false

    # PaymentTransaction
    # change_column_null :payment_transactions, :stripe_event_id, false

    # Page
    change_column_null :pages, :account_id, false

    # OrganizationsUser
    change_column_null :organizations_users, :organization_id, false
    change_column_null :organizations_users, :user_id, false

    # LineItem
    change_column_null :line_items, :line_itemable_id, false
    change_column_null :line_items, :line_itemable_type, false
    change_column_null :line_items, :quantity, false

    # # InvoiceItem
    # change_column_null :invoice_items, :product_id, false

    # Invoice
    change_column_null :invoices, :billable_id, false
    change_column_null :invoices, :billable_type, false

    # EditableField
    # change_column_null :editable_fields, :page_id, false
    change_column_null :editable_fields, :label, false
    change_column_null :editable_fields, :kind, false

    # Category
    # change_column_null :categories, :identifier, false

    # Author
    # change_column_null :authors, :first_name, false
    # change_column_null :authors, :last_name, false
    change_column_null :authors, :email, false

    # ArgumentsArgumentable
    change_column_null :arguments_argumentables, :argumentable_id, false
    change_column_null :arguments_argumentables, :argumentable_type, false

    # ApplicationFeeRefund
    change_column_null :application_fee_refunds, :payment_transaction_id, false

    # AppOption
    change_column_null :app_options, :name, false

    # Moodle::Module
    change_column_null :moodle_modules, :lms_data, false

    # AccessHistory
    change_column_null :access_histories, :account_id, false
    change_column_null :access_histories, :rationale, false

    # Product
    change_column_null :products, :account_id, false

    # Moodle::Group
    change_column_null :moodle_groups, :lms_data, false

    # RiseUp::TrainingPath
    change_column_null :rise_up_training_paths, :lms_id, false

    # Yunoo::Course
    change_column_null :yunoo_courses, :identifier, false

    # Yunoo::Path
    change_column_null :yunoo_paths, :identifier, false

    # Organization
    change_column_null :organizations, :account_id, false
    change_column_null :organizations, :name, false

    # OrganizationCredit
    change_column_null :organization_credits, :account_id, false
    change_column_null :organization_credits, :organization_id, false

    # Ticket
    change_column_null :tickets, :account_id, false
    change_column_null :tickets, :first_name, false
    change_column_null :tickets, :last_name, false
    change_column_null :tickets, :email, false

    # User
    change_column_null :users, :account_id, false
    change_column_null :users, :email, false

    # Language
    change_column_null :languages, :code, false
    change_column_null :languages, :name, false

    # ThreeSixtyLearning::Session, Program, PathSession, Path
    change_column_null :three_sixty_learning_sessions, :lms_id, false
    change_column_null :three_sixty_learning_programs, :lms_id, false
    change_column_null :three_sixty_learning_path_sessions, :lms_id, false
  end
end
