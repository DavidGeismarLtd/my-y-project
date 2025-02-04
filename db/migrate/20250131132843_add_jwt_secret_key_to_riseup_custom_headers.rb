class AddJwtSecretKeyToRiseupCustomHeaders < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_custom_headers, :jwt_secret_key_kind, :string, default: 'rise_up'
  end
end
