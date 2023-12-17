class AddOnBoardingTutorialCurrentStepToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :onboarding_tutorial_current_step, :integer, default: 0
    add_column :users, :onboarding_tutorial_completed, :boolean, default: false
  end
end
