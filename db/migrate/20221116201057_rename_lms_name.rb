class RenameLmsName < ActiveRecord::Migration[6.1]
  def change
    rename_column :programs, :lms_title, :lms_name
  end
end
