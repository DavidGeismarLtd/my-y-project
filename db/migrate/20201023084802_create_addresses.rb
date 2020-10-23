class CreateAddresses < ActiveRecord::Migration[6.0]
  def change
    create_table :addresses do |t|
      t.references :user, null: false, foreign_key: true
      t.string :first_name
      t.string :last_name
      t.string :company_name
      t.string :line_1
      t.string :line_2
      t.string :zipcode
      t.string :city

      t.timestamps
    end
  end
end
