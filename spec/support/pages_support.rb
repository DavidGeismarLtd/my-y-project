# frozen_string_literal: true

module PagesSupport
  def create_page(name, account)
    editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
    editables = YAML.safe_load(File.open(editable_config_path.to_s))
    editables['pages'].each do |page_name, page_config|
      next unless page_name == name

      page = Page.create(
        account_id: account.id,
        name: page_name,
        description: page_config['description'],
        kind: page_config['kind']
      )
      page_config['fields'].each do |field_name, field_config|
        EditableField.create({
                               account_id: account.id,
                               label: field_name,
                               kind: field_config['kind'],
                               value_fr: field_config['value_fr'],
                               value_en: field_config['value_en'],
                               page_id: page.id
                             })
      end
    end
  end
end
