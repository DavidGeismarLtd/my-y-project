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
        Account.find_each do |account|
          page = Page.find_or_create_by(name: page_name, account: account) do |current_page|
            current_page.description = page_config['description']
            current_page.kind = page_config['kind']
          end
          page_config['fields'].each do |field_name, field_config|
            EditableField.create(
               account: account,
               label: field_name,
               kind: field_config['kind'],
               value: field_config['value'],
               page: page
            )
          end
        end
      end
    end

    task destroy_old_pages_and_fields: :environment do
      %w[
        home
        our_mission
        expertise
        contact
        pedagogical_method
        financing
        legal_notice
        house_rules
        confidentiality
      ].each do |old_page_name|
        Page.where(
          name: old_page_name
        ).destroy_all
      end
    end

    task rename_and_update_value_fields: :environment do
      our_mission_id = Page.find_by_name('our_mission').id
      home_id = Page.find_by_name('home').id
      (1..4).each do |num|
        # our mission values
        value_title = EditableField.where(label: "value_#{num}_title", page_id: our_mission_id).first
        value_title.label = "value_#{num - 1}_title"
        value_title.save(validate: false)
        value_description = EditableField.where(label: "value_#{num}_description", page_id: our_mission_id).first
        value_description.label = "value_#{num - 1}_description"
        value_description.save(validate: false)
        # home page values
        value_title = EditableField.where(label: "value_#{num}_title", page_id: home_id).first
        value_title.label = "value_#{num - 1}_title"
        value_title.save(validate: false)
        value_description = EditableField.where(label: "value_#{num}_description", page_id: home_id).first
        value_description.label = "value_#{num - 1}_description"
        value_description.save(validate: false)
      end
    end
  end
end
