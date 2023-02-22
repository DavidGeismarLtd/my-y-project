class RemoveNotNullConstraintOnCategoryAndAuthorOnPrograms < ActiveRecord::Migration[6.0]
  def change
    change_column_null :programs, :author_id, true
    # change_column_null :programs, :category_id, true
  end
end
