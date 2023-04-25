class CreateTrainings < ActiveRecord::Migration[6.0]
  def change
    create_table :trainings do |t|
      t.string :title
      t.string :headline
      t.text :description
      t.integer :price_in_cents
      t.integer :duration_in_hours
      t.references :trainer, null: false, foreign_key: true
      # t.references :category, null: false, foreign_key: true

      t.timestamps
    end
  end
end
