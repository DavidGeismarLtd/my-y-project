class AddMoodleConfigToGlobalConfig < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :moodle_api_key_ciphertext, :text
    add_column :global_configs, :moodle_lms_base_url, :string
  end
end
