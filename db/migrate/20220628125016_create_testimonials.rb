class CreateTestimonials < ActiveRecord::Migration[6.1]
  def change
    create_table :testimonials do |t|
      t.references :account, null: false, foreign_key: true
      t.string :learner_full_name
      t.text :content
      t.string :title
      t.timestamps
    end

    create_table :products_testimonials do |t|
      t.references :account, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :testimonial, null: false, foreign_key: true
      t.timestamps
    end
  end
end
