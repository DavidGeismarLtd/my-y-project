class CreateThreeSixtyLearningSteps < ActiveRecord::Migration[7.0]
  def change
    create_table :three_sixty_learning_steps do |t|
      t.references :account, null: false, foreign_key: true
      t.references :path, null: false, foreign_key: { to_table: :three_sixty_learning_paths }
      t.string :lms_id, null: false
      t.jsonb :lms_data, null: false
    end
    add_index :three_sixty_learning_steps, [:lms_id, :path_id], unique: true
    ThreeSixtyLearning::Path.find_each do |path|
      next unless path.lms_data['steps'].present?
      path.lms_data['steps']&.each do |lms_step|
        Mobility.with_locale(path.account.default_locale) do
         ThreeSixtyLearning::Step.upsert_from_360(lms_step, path, path.account_id)
        end
      end
    end
  end
end
