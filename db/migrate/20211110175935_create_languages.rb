class CreateLanguages < ActiveRecord::Migration[6.0]
  def change
    create_table :languages do |t|
      t.string :code
      t.string :name
      t.timestamps null: false
    end
    data = {
      "fr":    "French",
      "en":    "English",
      "de":    "German",
      "es":    "Spanish",
      "it":    "Italian",
      "ru":    "Russian",
      "pt":    "Portuguese",
    }

    data.each do |key, value|
      Language.create(
        code: key,
        name: value
      )
    end
  end
end
