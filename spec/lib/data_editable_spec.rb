require 'rails_helper'

RSpec.describe EditableFieldsCollection do
  let!(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:author) { create(:author, account:) }
  let(:field) { author }
  let(:param) { :first_name }
  let(:data_editable) { DataEditable.new(field, param) }

  before { ActsAsTenant.current_tenant = account }

  describe 'route' do
    it 'should return the correct Update route for the given ressource' do
      expect(data_editable.route).to eq "/authors/#{field.id}"
    end
  end

  describe 'value' do
    it 'returns value based on the field and param provided' do
      expect(data_editable.value).to eq field.send(param)
    end
  end
end
