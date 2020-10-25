class CreateFaqItems < ActiveRecord::Migration[6.0]
  def change
    create_table :faq_items do |t|
      t.string :question
      t.text :answer
      t.integer :position
    end
  end
end
