class DropTableContactFormSubmissions < ActiveRecord::Migration[6.0]
  def change
    drop_table :contact_form_submissions
  end
end
