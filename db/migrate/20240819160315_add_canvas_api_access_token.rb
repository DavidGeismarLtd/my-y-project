class AddCanvasApiAccessToken < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :canvas_api_access_token_ciphertext, :text
  end
end
