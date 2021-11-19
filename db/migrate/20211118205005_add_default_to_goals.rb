class AddDefaultToGoals < ActiveRecord::Migration[6.1]
  def up
    change_column_default :programs, :goals, ""
  end

  def down
    change_column_default :programs, :goals, nil
  end
end
