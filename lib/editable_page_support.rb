module EditablePageSupport
  def create_page_and_fields
    editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
    editables = YAML.safe_load(File.open(editable_config_path.to_s))

    editables['pages'].each do |page_name, page_config|
      page = pages.find_or_create_by!(name: page_name) do |current_page|
        current_page.description = page_config['description']
        current_page.kind = page_config['kind']
      end
      page_config['fields'].each do |field_name, field_config|
        editable_fields.create!(
           label: field_name,
           kind: field_config['kind'],
           value: field_config['value'],
           page: page
         )
      end
    end
  end
end
