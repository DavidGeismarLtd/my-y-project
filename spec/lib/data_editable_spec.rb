require 'rails_helper'
RSpec.describe EditableFieldsCollection do
  before(:each) do
    create(:author)
  end
  let(:field) { Author.first }
  let(:param) { :first_name }
  let(:data_editable) { DataEditable.new(field, param) }
  describe 'route' do
    it 'should return the correct Update route for the given ressource' do
      expect(data_editable.route).to eq "/authors/#{field.id}"
    end
  end

  describe 'value' do
    it 'should return the correct value based on the field and param provided' do
      expect(data_editable.value).to eq field.send(param)
    end
  end
end
