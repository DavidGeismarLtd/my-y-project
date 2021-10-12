class AddMainVideoToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :header_video, :string
  end
end
