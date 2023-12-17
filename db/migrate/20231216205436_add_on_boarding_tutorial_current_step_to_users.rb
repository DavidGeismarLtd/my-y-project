class AddOnBoardingTutorialCurrentStepToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :onboarding_tour_current_step, :integer, default: 0
    add_column :users, :onboarding_tour_completed, :boolean, default: false
    User.update_all(onboarding_tour_completed: true)  
  end
end
