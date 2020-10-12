class Add360DataToProgram < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :lms_data, :jsonb, null: false, default: '{}'
    add_index  :programs, :lms_data, using: :gin
  end
end
