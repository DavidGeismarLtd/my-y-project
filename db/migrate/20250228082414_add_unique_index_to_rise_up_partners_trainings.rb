class AddUniqueIndexToRiseUpPartnersTrainings < ActiveRecord::Migration[7.0]
  def change
    add_index :rise_up_partners_trainings, [:account_id, :partner_id, :training_id], unique: true, name: 'index_unique_partners_trainings'
    add_index :rise_up_partners_training_paths, [:account_id, :partner_id, :training_path_id], unique: true, name: 'index_unique_partners_training_paths'
  end
end
