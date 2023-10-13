module EditablePageSupport
  def create_pages_and_fields
    editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
    editables = YAML.safe_load(File.open(editable_config_path.to_s))

    editables['pages'].each do |page_name, page_config|
      page = pages.find_or_create_by(name: page_name) do |current_page|
        current_page.description = page_config['description']
        current_page.kind = page_config['kind']
        current_page.meta_description = page_config['meta_description']
        current_page.og_description = page_config['og_description']
        current_page.seo_title = page_config['seo_title']
        current_page.og_title = page_config['og_title']
      end
      page_config['fields'].each do |field_name, field_config|
        editable_fields.create(
          label: field_name,
          kind: field_config['kind'],
          value_fr: field_config['value_fr'],
          value_en: field_config['value_en'],
          page:
        )
      end
    end
  end
end
