class FixNotNullConstraintsForBooleanColumns < ActiveRecord::Migration[7.0]
  def change
     # Category
     change_column_null :categories, :display_image, false, false
     change_column_default :categories, :display_image, false
 
     # BillingDetail
     change_column_null :billing_details, :send_invoice_after_checkout, false, false
     change_column_default :billing_details, :send_invoice_after_checkout, false
 
     # AccountsLanguage
     change_column_null :accounts_languages, :is_default, false, false
     change_column_default :accounts_languages, :is_default, false
 
     # RiseUp::Session
     change_column_null :rise_up_sessions, :fully_booked, false, false
     change_column_default :rise_up_sessions, :fully_booked, false
 
     # Organization
     change_column_null :organizations, :create_collaborator_on_lms_from_import, false, false
     change_column_default :organizations, :create_collaborator_on_lms_from_import, false
     change_column_null :organizations, :allow_buy_budget, false, false
     change_column_default :organizations, :allow_buy_budget, false
     change_column_null :organizations, :enable_collaborator_upload, false, false
     change_column_default :organizations, :enable_collaborator_upload, false
     change_column_null :organizations, :allow_quote_requests, false, false
     change_column_default :organizations, :allow_quote_requests, false
 
     # OrganizationCredit
     change_column_null :organization_credits, :swappable, false, false
     change_column_default :organization_credits, :swappable, false
 
     # User
     change_column_null :users, :onboarding_tour_completed, false, false
     change_column_default :users, :onboarding_tour_completed, false
 
     # ThreeSixtyLearning::Session
     change_column_null :three_sixty_learning_sessions, :fully_booked, false, false
     change_column_default :three_sixty_learning_sessions, :fully_booked, false
 
     # RiseUp::SessionGroup
     change_column_null :rise_up_session_groups, :fully_booked, false, false
     change_column_default :rise_up_session_groups, :fully_booked, false
 
     # Moodle::Course
     change_column_null :moodle_courses, :fully_booked, false, false
     change_column_default :moodle_courses, :fully_booked, false
  end
end
