class DropProgramIdInArgumentPrograms < ActiveRecord::Migration[6.1]
  def change
    # TODO THIS MIGRATION SHOULD be deleted and recreated in the nextMR
    rename_table('arguments_programs', 'arguments_argumentables')
  end
end
