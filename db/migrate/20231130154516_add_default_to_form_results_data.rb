class AddDefaultToFormResultsData < ActiveRecord::Migration[7.0]
  def change
    change_column_default :form_results, :data, {}
  end
end
