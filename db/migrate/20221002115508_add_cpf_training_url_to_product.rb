class AddCpfTrainingUrlToProduct < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :cpf_training_url, :string
  end
end
