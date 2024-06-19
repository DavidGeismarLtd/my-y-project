class PopulateTitleSubtitleOfCatalogs < ActiveRecord::Migration[7.0]
  def change
    Account.find_each do |account|
      account.available_languages.each do |lang|
        Mobility.with_locale lang.code do
          default_catalog = Catalog.find_by(account: account, is_default: true)
          page = Page.find_by(account:, name: 'catalogue')
          title_field = page ? page.editable_fields.find_by(label: 'title').value : "Default Public Catalog"
          subtitle_field = page ? page.editable_fields.find_by(label: 'subtitle').value : "This is the default public catalog."
          # only extract text value here (Nokokgir)
          default_catalog.title = Nokogiri::HTML(title_field).text
          default_catalog.subtitle = Nokogiri::HTML(subtitle_field.).text
          default_catalog.save
        end
      end
    end
  end
end
