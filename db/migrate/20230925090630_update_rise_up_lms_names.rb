class UpdateRiseUpLmsNames < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_sessions, :lms_name, :string
  end
end
