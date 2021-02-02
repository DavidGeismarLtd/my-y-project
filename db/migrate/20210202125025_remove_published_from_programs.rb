class RemovePublishedFromPrograms < ActiveRecord::Migration[6.0]
  def change
    remove_column :programs, :published, :boolean
  end
end
