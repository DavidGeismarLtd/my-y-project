class CreateFaQs < ActiveRecord::Migration[6.1]
  def change
    create_table :frequently_asked_questions do |t|
     t.references :account, null: false, foreign_key: true
     t.timestamps
   end
   create_table :frequently_asked_questions_products do |t|
      t.references :account, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :frequently_asked_question, null: false, foreign_key: true, index: { name: :index_faqs_products_on_faq_id }
    end
  end
end
