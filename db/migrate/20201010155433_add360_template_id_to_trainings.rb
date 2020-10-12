class Add360TemplateIdToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :template_id_360, :string
  end
end
