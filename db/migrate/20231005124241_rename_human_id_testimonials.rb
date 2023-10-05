class RenameHumanIdTestimonials < ActiveRecord::Migration[7.0]
  def change
    rename_column :testimonials, :human_id, :identifier
  end
end
