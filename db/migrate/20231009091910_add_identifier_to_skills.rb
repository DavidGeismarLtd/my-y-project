class AddIdentifierToSkills < ActiveRecord::Migration[7.0]
  def change
    add_column :skills, :identifier, :string
    # add unique index identifier account
    add_index :skills, [:identifier, :account_id], unique: true

    Skill.find_each do |skill|
      skill.update!(identifier: skill.slug)
    end

    # identifier can't be null
    change_column_null :skills, :identifier, false
  end
end
