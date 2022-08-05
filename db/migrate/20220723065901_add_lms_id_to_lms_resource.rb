class AddLmsIdToLmsResource < ActiveRecord::Migration[6.1]
  def change
    add_column :skills, :lms_id, :string
    add_column :groups, :lms_id, :string
    add_column :programs, :lms_id, :string
    add_column :courses, :lms_id, :string
    add_column :sessions, :lms_id, :string
    add_index(:skills, %i[lms_id account_id])
    add_index(:groups, %i[lms_id account_id])
    add_index(:programs, %i[lms_id account_id])
    add_index(:courses, %i[lms_id account_id])
    add_index(:sessions, %i[lms_id account_id])
  end
end
