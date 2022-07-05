class RemoveHeaderVideoFromPrograms < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :header_video
  end
end
