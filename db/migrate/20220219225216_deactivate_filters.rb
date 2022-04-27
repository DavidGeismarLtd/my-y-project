class DeactivateFilters < ActiveRecord::Migration[6.1]
  def change
    # bit confused this migration already ran
    # but the previous ones did not
    # is this not going to break ?
    add_column :global_configs, :active_languages_filter, :boolean, default: true
    add_column :global_configs, :active_skills_filter, :boolean, default: true
  end
end
