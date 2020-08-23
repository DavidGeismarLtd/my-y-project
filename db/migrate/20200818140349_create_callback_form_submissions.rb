class CreateCallbackFormSubmissions < ActiveRecord::Migration[6.0]
  def change
    create_table :callback_form_submissions do |t|
      t.string :first_name
      t.string :last_name
      t.string :email
      t.string :message
      t.string :phone_number
      t.references :training, null: false, foreign_key: true
      
      t.timestamps
    end
  end
end
