class RemoveYunooTitleFromPrograms < ActiveRecord::Migration[6.1]
  def up
    remove_column :programs, :yunoo_title
  end

  def down
    add_column :programs, :yunoo_title, :string
  end
end
