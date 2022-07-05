class AddDefaultToDUrations < ActiveRecord::Migration[6.1]
    def up
      change_column_default :courses, :duration_in_hours, 0
      change_column_default :courses, :duration_in_minutes, 0
    end

    def down
      change_column_default :courses, :duration_in_hours, nil
      change_column_default :courses, :duration_in_minutes, nil
    end
end
