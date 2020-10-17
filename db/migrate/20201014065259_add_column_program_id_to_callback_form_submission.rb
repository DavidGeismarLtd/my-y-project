class AddColumnProgramIdToCallbackFormSubmission < ActiveRecord::Migration[6.0]
  def change
    add_reference :callback_form_submissions, :program, index: true
  end
end
