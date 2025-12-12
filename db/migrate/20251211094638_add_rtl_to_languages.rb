class AddRtlToLanguages < ActiveRecord::Migration[7.2]
  def change
    add_column :languages, :rtl, :boolean, default: false, null: false

    # Set RTL for known RTL languages
    reversible do |dir|
      dir.up do
        rtl_language_codes = %w[ar ar-SA he he-IL fa fa-IR ur ur-PK]
        Language.where(code: rtl_language_codes).update_all(rtl: true)
      end
    end
  end
end
