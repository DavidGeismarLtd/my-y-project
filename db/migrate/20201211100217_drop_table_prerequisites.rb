class DropTablePrerequisites < ActiveRecord::Migration[6.0]
  def down
    create_table :program_pre_requisites do |t|
      t.string :description
      t.references :program, null: false, foreign_key: true
      t.timestamps
    end
  end

  def up
    drop_table :program_pre_requisites
  end
end
