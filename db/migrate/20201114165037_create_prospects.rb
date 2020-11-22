class CreateProspects < ActiveRecord::Migration[6.0]
  def change
    create_table :prospects do |t|
      t.string :sellsy_prospect_id
      t.string :third_name
      t.string :third_type
      t.string :contact_name
      t.string :contact_forename
      t.string :contact_email
      t.string :contact_mobile

      t.timestamps
    end
  end
end
