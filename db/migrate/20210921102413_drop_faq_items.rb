class DropFaqItems < ActiveRecord::Migration[6.0]
  def change
    drop_table :faq_items
  end
end
