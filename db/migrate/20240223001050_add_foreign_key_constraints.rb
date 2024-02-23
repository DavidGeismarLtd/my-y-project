class AddForeignKeyConstraints < ActiveRecord::Migration[7.0]
  def change
      # ThreeSixtyLearning::ProductsSession constraints
      add_foreign_key :three_sixty_learning_products_sessions, :accounts, column: :account_id
      add_foreign_key :three_sixty_learning_products_sessions, :products, column: :product_id
      add_foreign_key :three_sixty_learning_products_sessions, :three_sixty_learning_sessions, column: :session_id

      # ThreeSixtyLearning::ProductsPathSession constraints
      add_foreign_key :three_sixty_learning_products_path_sessions, :accounts, column: :account_id
      add_foreign_key :three_sixty_learning_products_path_sessions, :products, column: :product_id
      # add_foreign_key :three_sixty_learning_products_path_sessions, :three_sixty_learning_path_sessions, column: :path_session_id

      # ThreeSixtyLearning::CoursesProgram constraints
      add_foreign_key :three_sixty_learning_courses_programs, :accounts, column: :account_id

      # RiseUp::SessionsSessionGroup constraints
      add_foreign_key :rise_up_sessions_session_groups, :rise_up_session_groups, column: :rise_up_session_group_id
      add_foreign_key :rise_up_sessions_session_groups, :rise_up_sessions, column: :rise_up_session_id

      # RiseUp::ProductsSessionGroup constraints
      add_foreign_key :rise_up_products_session_groups, :accounts, column: :account_id
      add_foreign_key :rise_up_products_session_groups, :products, column: :product_id
      add_foreign_key :rise_up_products_session_groups, :rise_up_session_groups, column: :rise_up_session_group_id

      # TrainingBudgetTransaction constraints
      add_foreign_key :training_budget_transactions, :accounts, column: :account_id
      # add_foreign_key :training_budget_transactions, :organizations, column: :organization_id
      add_foreign_key :training_budget_transactions, :payment_transactions, column: :payment_transaction_id
  end
end
