class AddAuthorIdToPrograms < ActiveRecord::Migration[6.0]
  def change
     add_reference :programs, :author, index: true
     add_reference :callback_form_submissions, :author, index: true
     remove_column :programs, :trainer_id
     remove_column :callback_form_submissions, :training_id

  end
end
