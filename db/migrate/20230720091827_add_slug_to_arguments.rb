class AddSlugToArguments < ActiveRecord::Migration[7.0]
  def change
    add_column :arguments, :identifier, :string
    remove_column :arguments, :description
    add_index :arguments, [:identifier, :account_id], unique: true

    Argument.find_each do |argument|
      account = argument.account
      default_language_description = argument.send("description_#{account.default_language_code}")
      if default_language_description.present?
        identifier = default_language_description.parameterize.first(29)
        argument.update!(identifier: identifier, description: default_language_description[0..39])
        next
      end
      account.alternate_languages_codes.each do |alternate_lang_code|
        alternate_description = argument.send("description_#{alternate_lang_code}")
        if alternate_description.present?
          identifier = alternate_description.parameterize.first(29)
          argument.update!(identifier: identifier, description: alternate_description[0..39])
          break
        end
      end
    end
  end
end
