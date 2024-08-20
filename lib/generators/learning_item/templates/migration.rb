class Create<%= @lms_name.classify %><%= name.classify.pluralize %> < ActiveRecord::Migration[7.0]
  def change
    create_table :<%= @lms_name.underscore %>_<%= name.underscore.pluralize %> do |t|
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.string :lifecycle, default: 'live'
      t.string :slug

      t.references :account, null: false, foreign_key: true
      t.index %i[slug account_id], unique: true
      t.timestamps
    end

    add_index :<%= @lms_name.underscore %>_<%= name.underscore.pluralize %>, [:lms_id, :account_id], unique: true
  end
end