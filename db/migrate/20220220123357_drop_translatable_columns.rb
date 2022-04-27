class DropTranslatableColumns < ActiveRecord::Migration[6.1]
  def change
    # THIS IS OKAY because all those columns are now in the mobility tables
    remove_column :programs, :headline
    remove_column :programs, :og_description
    remove_column :programs, :og_title
    remove_column :programs, :seo_title
    remove_column :programs, :short_description
    remove_column :programs, :goals
    remove_column :programs, :meta_description
    remove_column :authors, :bio
    remove_column :authors, :headline
  end
end
