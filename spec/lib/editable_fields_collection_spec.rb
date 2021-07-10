# frozen_string_literal: true

require 'rails_helper'
RSpec.describe EditableFieldsCollection do
  pending 'this breaks because there is no more author'
  def create_editable_fields(_account)
    create :editable_field, :with_text, label: 'field_with_text', account: Account.first
    create :editable_field, :with_image, label: 'field_with_image', account: Account.first
  end

  before(:all) do
    account = create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program'
    )
    create_editable_fields(account)
  end

  let(:fields) do
    EditableFieldsCollection.new(
      {
        first_name: Author.all,
        value: EditableField.all
      }
    )
  end

  describe '.new' do
    describe 'takes a config of editables and builds a constant time accessible data structure from it' do
      it 'creates top level keys with the name of the classes of the object given underscored' do
        pending('fix')
        expect(fields.collection.keys).to match_array %i[editable_field author]
      end

      it 'creates second level keys based on the label of the objects given' do
        expect(fields.collection[:editable_field][:value].keys).to match_array %w[field_with_text field_with_image]
        expect(fields.collection[:author][:first_name].keys).to match_array %w[Paul]
      end

      it 'creates a DataEditable entry for each instance given' do
        pending('fix')
        Category.all.each do |author|
          expect(fields.collection[:author][:first_name][author.label]).to be_kind_of DataEditable
        end
        EditableField.all.each do |editable|
          expect(fields.collection[:editable_field][:value][editable.label]).to be_kind_of DataEditable
        end
      end
    end
  end

  describe '[]' do
    it 'it finds the corresponding dataEditable in the collection' do
      pending('fix')
      author_id = Category.find_by_name('dpc').id
      target = fields[:author][:first_name]['dpc']
      expect(target.instance.id).to eq author_id
    end

    it 'it fallsback to editable_field default first level key if it doesnt find the key' do
      pending('fix')
      field_id = EditableField.find_by_label('field_with_text').id
      target = fields['field_with_text']
      expect(target.instance.id).to eq field_id
    end

    it 'raises a missing key error if it doesnt find the key' do
      pending('fix')
      missing_key = 'missing key'
      expect { fields[missing_key] }.to raise_error(KeyError)
    end
  end
end
