class YunooCustomFields < ActiveRecord::Migration[7.0]
  def change
    create_table :yunoo_custom_field_definitions do |t|
      # entity
      t.belongs_to :account, null: false
      t.string :entity_type, null: false
      t.string :field_type, null: false
      t.string :name, null: false
    end

    create_table :yunoo_custom_field_values do |t|
      t.belongs_to :account, null: false
      # is this valid ?
      t.belongs_to :custom_field_definition, null: false, index: { name: 'index_ycfd_on_ycfd_id' },  foreign_key: { to_table: :yunoo_custom_field_definitions }
      t.belongs_to :entity, polymorphic: true, null: false, index: { name: 'index_ycfv_on_entity_id' }
      t.text :value
    end
  end
end
