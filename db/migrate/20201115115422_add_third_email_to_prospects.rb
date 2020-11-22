class AddThirdEmailToProspects < ActiveRecord::Migration[6.0]
  def change
    add_column :prospects, :third_email, :string
  end
end
