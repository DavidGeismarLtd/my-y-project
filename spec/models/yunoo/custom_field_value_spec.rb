# == Schema Information
#
# Table name: yunoo_custom_field_values
#
#  id                         :bigint           not null, primary key
#  entity_type                :string           not null
#  value                      :text
#  account_id                 :bigint           not null
#  custom_field_definition_id :bigint           not null
#  entity_id                  :bigint           not null
#
# Indexes
#
#  index_ycfd_on_ycfd_id                          (custom_field_definition_id)
#  index_ycfv_on_entity_id                        (entity_type,entity_id)
#  index_yunoo_custom_field_values_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (custom_field_definition_id => yunoo_custom_field_definitions.id)
#
# spec/models/yunoo/custom_field_value_spec.rb
require 'rails_helper'

RSpec.describe Yunoo::CustomFieldValue, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:custom_field_definition) { create(:yunoo_custom_field_definition, account:) }
  let(:user) { create(:user, account:) }
  let(:custom_field_value) do
    build(:yunoo_custom_field_value, account:, custom_field_definition:, entity: user)
  end

  it 'is valid with valid attributes' do
    expect(custom_field_value).to be_valid
  end

  it 'is not valid without a custom_field_definition' do
    custom_field_value.custom_field_definition = nil
    expect(custom_field_value).not_to be_valid
  end

  it 'is not valid without an entity' do
    custom_field_value.entity = nil
    expect(custom_field_value).not_to be_valid
  end

  it 'is not valid without an entity_type' do
    custom_field_value.entity_type = nil
    expect(custom_field_value).not_to be_valid
  end

  it 'is not valid without an entity_id' do
    custom_field_value.entity_id = nil
    expect(custom_field_value).not_to be_valid
  end

  it 'is valid with a product entity type' do
    product = create(:product, account:) # Assuming you have a Product factory
    custom_field_value.entity = product
    custom_field_value.entity_type = 'Product'
    custom_field_value.entity_id = product.id
    expect(custom_field_value).to be_valid
  end

  it 'belongs to a custom field definition' do
    expect(custom_field_value.custom_field_definition).to eq(custom_field_definition)
  end

  it 'belongs to an entity (polymorphic association)' do
    expect(custom_field_value.entity).to eq(user)
  end
end
