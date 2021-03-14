class CreateGlobalConfig < ActiveRecord::Migration[6.0]
  def change
    create_table :global_configs do |t|
      t.string :button_color
    end
  end
end
