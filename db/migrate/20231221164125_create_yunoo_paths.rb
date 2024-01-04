class CreateYunooPaths < ActiveRecord::Migration[7.0]
  def change
    create_table :yunoo_paths do |t|
      t.belongs_to :account, null: false, foreign_key: true
      t.timestamps
    end
    
    create_table :yunoo_paths_steps do |t|
      t.belongs_to :account, null: false, foreign_key: true
      t.integer :position
      t.references :yunoo_path, null: false, foreign_key: true
      # polymorphic association step
      t.references :step, polymorphic: true, index: true
      t.timestamps
    end

    create_table :yunoo_courses do |t|
      t.belongs_to :account, null: false, foreign_key: true
      t.timestamps
    end
  end
end
