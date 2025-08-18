# lib/tasks/custom_fields.rake
namespace :custom_fields do
  desc 'Create a custom field definition
  Usage:
    rake custom_fields:create["club_number","organization","string","Acme Inc","true"]'

  task :create, %i[name entity_type field_type account_name required] => [:environment] do |_task, args|
    # --- find account
    account = Account.find_by(name: args[:account_name])
    raise "Account not found: #{args[:account_name].inspect}" unless account

    # --- normalize inputs
    name        = args[:name].to_s
    entity_type = args[:entity_type].to_s.demodulize.underscore # "Organization" -> "organization"
    field_type  = args[:field_type].to_s.downcase               # keep as strings per your enum
    required    = to_bool(args[:required])

    # --- optional: validate enums early (helps with fast feedback)
    valid_entity_types = %w[product user organization]
    valid_field_types  = %w[string text integer float boolean date datetime]
    unless valid_entity_types.include?(entity_type)
      raise "Invalid entity_type #{entity_type.inspect}. Allowed: #{valid_entity_types.join(', ')}"
    end
    unless valid_field_types.include?(field_type)
      raise "Invalid field_type #{field_type.inspect}. Allowed: #{valid_field_types.join(', ')}"
    end

    # --- create!
    record = Yunoo::CustomFieldDefinition.create!(
      name: name,
      entity_type: entity_type,
      field_type: field_type,
      required: required,
      account: account
    )

    puts "Created CustomFieldDefinition ##{record.id} "\
         "(name=#{record.name.inspect}, entity_type=#{record.entity_type}, "\
         "field_type=#{record.field_type}, required=#{record.required}, account_id=#{account.id})"
  rescue ActiveRecord::RecordInvalid => e
    puts "Failed: #{e.record.errors.full_messages.join(', ')}"
    raise
  end

  # bool caster
  def to_bool(val)
    return false if val.nil?
    str = val.to_s.strip.downcase
    %w[1 true t yes y on].include?(str)
  end
end