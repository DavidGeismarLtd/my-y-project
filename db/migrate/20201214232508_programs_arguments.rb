class ProgramsArguments < ActiveRecord::Migration[6.0]
  def change
    rename_table :program_arguments, :arguments
    remove_column :arguments, :program_id
    create_join_table :arguments, :programs do |t|
      t.index [:argument_id, :program_id]
    end
  end
end
