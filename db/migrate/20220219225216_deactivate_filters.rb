class DeactivateFilters < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :active_languages_filter, :boolean, default: true
    add_column :global_configs, :active_skills_filter, :boolean, default: true
  end
end
