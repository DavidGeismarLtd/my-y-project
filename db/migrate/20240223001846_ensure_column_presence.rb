class EnsureColumnPresence < ActiveRecord::Migration[7.0]
  def change
    # ThreeSixtyLearning constraints
    change_column_null :three_sixty_learning_steps, :lms_id, false
    change_column_null :three_sixty_learning_paths, :lms_id, false
    change_column_null :three_sixty_learning_group_items, :item_id, false
    change_column_null :three_sixty_learning_group_items, :item_type, false
    change_column_null :three_sixty_learning_custom_fields, :account_id, false
    # change_column_null :three_sixty_learning_courses, :account_id, false
    
    # PaymentTransaction and InvoiceItem constraints
    # change_column_null :payment_transactions, :stripe_event_id, false
    # change_column_null :invoice_items, :product_id, false
    
    # General model constraints
    # change_column_null :categories, :identifier, false
    # change_column_null :authors, :first_name, false
    # change_column_null :authors, :last_name, false
    change_column_null :users, :email, false
    
    # RiseUp constraints
    change_column_null :rise_up_training_paths, :lms_id, false
    change_column_null :rise_up_modules, :lms_id, false
    change_column_null :rise_up_groups, :lms_id, false
    change_column_null :rise_up_custom_fields, :lms_id, false # Note: Ensure this is not duplicating the ThreeSixtyLearning::CustomField change
    
    # Moodle constraints
    change_column_null :moodle_courses, :lms_id, false # Ensure this
  end
end
