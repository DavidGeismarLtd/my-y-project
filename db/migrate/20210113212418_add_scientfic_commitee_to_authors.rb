class AddScientficCommiteeToAuthors < ActiveRecord::Migration[6.0]
  def change
    add_column :authors, :scientific_committee, :boolean, default: false
  end
end
