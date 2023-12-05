class RenameMagicFormsTable < ActiveRecord::Migration[7.0]
  def change
    rename_table :forms, :magic_forms_forms
    rename_table :form_results, :magic_forms_form_results
  end
end
