namespace :custom_fields do
  desc 'add languages'
  task :create, %i[name entity_type field_type account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    raise "Account not found" unless account
    Yunoo::CustomFieldDefinition.create!(name: args[:name], entity_type: args[:entity_type], field_type: args[:field_type], account: account)
  end
end