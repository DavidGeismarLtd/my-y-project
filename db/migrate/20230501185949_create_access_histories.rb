class CreateAccessHistories < ActiveRecord::Migration[7.0]
  def change
    create_table :access_histories do |t|
      t.belongs_to :registration, null: false, foreign_key: true
      # t.belongs_to :stripe_event, optional: true, foreign_key: true
      t.string :status, null: false
      t.timestamps
    end
  end
end
