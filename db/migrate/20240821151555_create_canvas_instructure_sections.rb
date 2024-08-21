class CreateCanvasInstructureSections < ActiveRecord::Migration[7.0]
  def change
    create_table :canvas_instructure_sections do |t|
      t.references :account, null: false, foreign_key: true
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.string :lifecycle, default: 'live'
      t.boolean :fully_booked, default: false
      t.datetime :start_date
      t.datetime :end_date
      t.string :slug
      t.integer :available_seats_count
      t.belongs_to :course, null: false, foreign_key: { to_table: :canvas_instructure_courses }
      t.index %i[slug account_id], unique: true
      t.timestamps
    end

    add_index :canvas_instructure_sections, [:lms_id, :account_id], unique: true, name: 'index_can_sections_on_lms_id_and_account_id'

    create_table :canvas_instructure_products_sections do |t|
      t.references :account, null: false, foreign_key: true
      t.belongs_to :product, null: false, foreign_key: true
      t.belongs_to :section, null: false, foreign_key: { to_table: :canvas_instructure_sections }, index: { name: 'index_products_sections_on_can_section_id' }

      t.timestamps
    end
  end
end