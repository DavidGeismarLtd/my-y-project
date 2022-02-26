class DropPublicationStatusFromProgram < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :publication_status
  end
end
