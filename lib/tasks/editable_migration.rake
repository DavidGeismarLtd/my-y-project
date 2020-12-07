# frozen_string_literal: true
# TODO add logs
require 'yaml'
namespace :editables do
  desc 'Sync 360 to Zedental'
  task migration: :environment do
    editable_config_path = Rails.root.join('config', 'editable', 'config.yml')
    editables = YAML.safe_load(File.open(editable_config_path.to_s))

    editables['pages'].each do |page_name, page_config|
      page = Page.create(
        name: page_name,
        description: page_config['description'],
        kind: page_config['kind']
      )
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
