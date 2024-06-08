class PopulateTitleSubtitleOfCatalogs < ActiveRecord::Migration[7.0]
  def change
    Account.find_each do |account|
      account.available_languages.each do |lang|
        Mobility.with_locale lang.code do
          default_catalog = Catalog.find_by(account: account, is_default: true)
          page = Page.find_by(account:, name: 'catalogue')
          title_field = page.editable_fields.find_by(label: 'title')
          subtitle_field = page.editable_fields.find_by(label: 'subtitle')
          default_catalog.title = title_field.value
          default_catalog.subtitle = subtitle_field.value
          default_catalog.save
        end
      end
    end
  end
end
