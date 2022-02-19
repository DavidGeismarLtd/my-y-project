class DropProgramIdInArgumentPrograms < ActiveRecord::Migration[6.1]
  def change
    remove_column :arguments_programs, :program_id
    
    rename_table('arguments_programs', 'arguments_argumentables')
  end
end
