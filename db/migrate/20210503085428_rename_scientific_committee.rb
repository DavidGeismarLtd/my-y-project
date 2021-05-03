class RenameScientificCommittee < ActiveRecord::Migration[6.0]
  def change
    rename_column :authors, :scientific_committee, :featured
  end
end
