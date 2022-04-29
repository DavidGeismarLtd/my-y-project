class RemoveNullConstraintProgramIdArgumentsArgumentable < ActiveRecord::Migration[6.1]
  def change
    change_column_null :arguments_argumentables, :program_id, true
  end
end
