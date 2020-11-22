class DropTableCallbackFormSubmissions < ActiveRecord::Migration[6.0]
  def change
    drop_table :callback_form_submissions
  end
end
