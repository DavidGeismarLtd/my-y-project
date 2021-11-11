class CreateLanguagesPrograms < ActiveRecord::Migration[6.0]
  def change
    create_table :languages_programs do |t|
      t.references :language, null: false, foreign_key: true
      t.references :program, null: false, foreign_key: true
    end
  end
end
