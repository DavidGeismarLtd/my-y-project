class AddTwitterLinkedinLink < ActiveRecord::Migration[7.0]
  def change
    add_column :authors, :twitter_url, :string
    add_column :authors, :linkedin_url, :string
  end
end
