class Create<%= @lms_name.classify %><%= name.classify.pluralize %> < ActiveRecord::Migration[7.0]
  def change
    create_table :<%= @lms_name.underscore %>_<%= name.underscore.pluralize %> do |t|
      t.references :account, null: false, foreign_key: true
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.string :lifecycle, default: 'live'
      t.boolean :fully_booked, default: false
      t.start_date :datetime
      t.end_date :datetime
      t.string :slug
      t.integer :available_seats_count
      t.belongs_to :<%= options[:belongs_to].underscore %>, null: false, foreign_key: true
      t.index %i[slug account_id], unique: true
      t.timestamps
    end

    add_index :<%= @lms_name.underscore %>_<%= name.underscore.pluralize %>, [:lms_id, :account_id], unique: true

    create_table :<%= @lms_name.underscore %>_products_<%= name.underscore.pluralize %> do |t|
      t.references :account, null: false, foreign_key: true
      t.belongs_to :product, null: false, foreign_key: true
      t.belongs_to :<%= @lms_name.underscore %>_<%= name.underscore %>, null: false, foreign_key: true

      t.timestamps
    end
  end
end