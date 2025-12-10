class UpdateIdentifierModels < ActiveRecord::Migration[7.0]
  def change
    change_column_null :arguments, :identifier, false
    change_column_null :frequently_asked_questions, :identifier, false
    change_column_null :testimonials, :identifier, false
  end
end
