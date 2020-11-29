class CreateArguments < ActiveRecord::Migration[6.0]
  def change
    create_table :program_arguments do |t|
      t.string :description
      t.string :icon
      t.references :program, null: false, foreign_key: true

      t.timestamps
    end
  end
end
