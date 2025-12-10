class AddIdentifierToFrequentlyAskedQuestions < ActiveRecord::Migration[7.0]
  def change
    add_column :frequently_asked_questions, :identifier, :string
    add_index :frequently_asked_questions, [:identifier, :account_id], unique: true
  end
end
