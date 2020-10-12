class Add360DataToProgram < ActiveRecord::Migration[6.0]
  def change
    add_column :trainings, :lms_data, :jsonb, null: false, default: '{}'
    add_index  :trainings, :lms_data, using: :gin
  end
end
