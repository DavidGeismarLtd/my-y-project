# == Schema Information
#
# Table name: yunoo_custom_field_definitions
#
#  id          :bigint           not null, primary key
#  entity_type :string           not null
#  field_type  :string           not null
#  name        :string           not null
#  required    :boolean          default(FALSE), not null
#  unique      :boolean          default(FALSE), not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_yunoo_custom_field_definitions_on_account_id  (account_id)
#  index_yunoo_custom_field_definitions_on_required    (required)
#  index_yunoo_custom_field_definitions_on_unique      (unique)
#
require 'rails_helper'

RSpec.describe Yunoo::CustomFieldDefinition, type: :model do
  let(:account) { create(:account) }
  let(:custom_field_definition) { build(:yunoo_custom_field_definition, account:) }

  it 'is valid with valid attributes' do
    expect(custom_field_definition).to be_valid
  end

  it 'is not valid without a name' do
    custom_field_definition.name = nil
    expect(custom_field_definition).not_to be_valid
  end

  it 'is not valid without an entity_type' do
    custom_field_definition.entity_type = nil
    expect(custom_field_definition).not_to be_valid
  end

  it 'is not valid without a field_type' do
    custom_field_definition.field_type = nil
    expect(custom_field_definition).not_to be_valid
  end

  it 'enforces uniqueness of name scoped to account_id and entity_type' do
    create(:yunoo_custom_field_definition, name: custom_field_definition.name, account:, entity_type: 'user')
    duplicate_custom_field = build(:yunoo_custom_field_definition, name: custom_field_definition.name,
                                                                   account:, entity_type: 'user')
    expect(duplicate_custom_field).not_to be_valid
  end

  it 'allows the same name for different entity_types under the same account' do
    create(:yunoo_custom_field_definition, name: custom_field_definition.name, account:, entity_type: 'user')
    different_entity_type_custom_field = build(:yunoo_custom_field_definition, name: custom_field_definition.name,
                                                                               account:, entity_type: 'product')
    expect(different_entity_type_custom_field).to be_valid
  end

  it 'allows the same name for the same entity_type under different accounts' do
    other_account = create(:account, name: 'Other Account', subdomain: 'other')
    create(:yunoo_custom_field_definition, name: custom_field_definition.name, account:, entity_type: 'user')
    other_account_custom_field = build(:yunoo_custom_field_definition, name: custom_field_definition.name,
                                                                       account: other_account, entity_type: 'user')
    expect(other_account_custom_field).to be_valid
  end
end
