class CreateCourses < ActiveRecord::Migration[6.0]
  def change
    create_table :courses do |t|
      t.string :yunoo_title
      t.jsonb :lms_data, null: false, default: '{}'
      t.index :lms_data, using: :gin
      t.timestamps
    end
  end
end
