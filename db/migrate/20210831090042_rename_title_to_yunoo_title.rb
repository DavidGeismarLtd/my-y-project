class RenameTitleToYunooTitle < ActiveRecord::Migration[6.0]
  def change
    rename_column :programs, :title, :yunoo_title
  end
end
