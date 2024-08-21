class Create<%= @lms_name.classify %><%= name.classify.pluralize %> < ActiveRecord::Migration[7.0]
  def change
    create_table :<%= @lms_name.underscore %>_<%= name.underscore.pluralize %> do |t|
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
      t.belongs_to :<%= options[:belongs_to].underscore %>, null: false, foreign_key: { to_table: :<%= @lms_name %>_<%= options[:belongs_to].underscore.pluralize %> }
      t.index %i[slug account_id], unique: true
      t.timestamps
    end

    add_index :<%= @lms_name.underscore %>_<%= name.underscore.pluralize %>, [:lms_id, :account_id], unique: true, name: 'index_<%= @lms_name.underscore.first(3) %>_<%= name.underscore.pluralize %>_on_lms_id_and_account_id'

    create_table :<%= @lms_name.underscore %>_products_<%= name.underscore.pluralize %> do |t|
      t.references :account, null: false, foreign_key: true
      t.belongs_to :product, null: false, foreign_key: true
      t.belongs_to :<%= name.underscore %>, null: false, foreign_key: { to_table: :<%= @lms_name %>_<%= name.underscore.pluralize %> }, index: { name: 'index_products_<%= name.underscore.pluralize %>_on_<%= @lms_name.first(3) %>_<%= name.underscore %>_id' }

      t.timestamps
    end
  end
end