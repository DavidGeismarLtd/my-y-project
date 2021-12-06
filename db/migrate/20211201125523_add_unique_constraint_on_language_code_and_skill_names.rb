class AddUniqueConstraintOnLanguageCodeAndSkillNames < ActiveRecord::Migration[6.1]
  def change
    add_index :languages, :code, unique: true
    add_index :skills, [:yunoo_name, :account_id], unique: true
  end
end
