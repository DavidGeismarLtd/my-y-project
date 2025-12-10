class AddLmsTitleToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :lms_title, :string
  end
end
