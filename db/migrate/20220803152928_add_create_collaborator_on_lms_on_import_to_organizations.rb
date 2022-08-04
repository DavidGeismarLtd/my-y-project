class AddCreateCollaboratorOnLmsOnImportToOrganizations < ActiveRecord::Migration[6.1]
  def change
    add_column :organizations, :create_collaborator_on_lms_from_import, :boolean, default: false
  end
end
