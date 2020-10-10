class Add360TemplateIdToTrainings < ActiveRecord::Migration[6.0]
  def change
    add_column :trainings, :template_id_360, :string
  end
end
