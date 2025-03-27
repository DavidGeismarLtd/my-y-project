class CreateOpportunities < ActiveRecord::Migration[7.0]
  def change
    create_table :opportunities do |t|
      t.references :account, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :status
      t.timestamps
    end
    
    drop_table :magic_forms_form_results
    drop_table :magic_forms_forms
  end
end
