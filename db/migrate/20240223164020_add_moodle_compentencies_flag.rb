class AddMoodleCompentenciesFlag < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :moodle_competencies_activated, :boolean, default: true
  end
end
