class AddHumanIdToTestimonials < ActiveRecord::Migration[6.1]
  def change
    add_column :testimonials, :human_id, :string
  end
end
