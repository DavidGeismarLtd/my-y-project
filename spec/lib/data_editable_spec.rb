require 'rails_helper'
RSpec.describe EditableFieldsCollection do

  before(:all) do
    create(:category, :dpc)
  end
  let(:field) { Category.first }
  let(:param) { :description }
  let(:data_editable) { DataEditable.new(field, param) }
  describe 'route' do
    it 'should return the correct Update route for the given ressource' do
      expect(data_editable.route).to eq "/categories/#{field.id}"
    end
  end
  
  describe 'value' do
    it 'should return the correct value based on the field and param provided' do
      expect(data_editable.value).to eq field.send(param)
    end
  end
end
