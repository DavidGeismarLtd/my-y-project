# frozen_string_literal: true

require 'yaml'
namespace :editables do
  namespace :migrations do
    # this should be used to add new pages or new fields
    # it will not update old fields
    desc 'Adds pages and editable fields without destroying the old ones'
    task add_fields_or_pages: :environment do
      editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
      editables = YAML.safe_load(File.open(editable_config_path.to_s))

      editables['pages'].each do |page_name, page_config|
        page = Page.find_or_create_by(name: page_name) do |current_page|
          current_page.description = page_config['description']
          current_page.kind = page_config['kind']
        end
        page_config['fields'].each do |field_name, field_config|
          EditableField.create({
                                 label: field_name,
                                 kind: field_config['kind'],
                                 value: field_config['value'],
                                 page_id: page.id
                               })
        end
      end
    end
  end
end
