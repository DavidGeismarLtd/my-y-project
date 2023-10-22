# frozen_string_literal: true

require 'rails_helper'

RSpec.describe EditableFieldsCollection do
  def create_editable_fields(account)
    build(:editable_field, :with_text, label: 'field_with_text', account:).save!
    build(:editable_field, :with_image, label: 'field_with_image', account:).save!
  end

  let!(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur,
      :with_default_language_fr,
      :with_shop,
      subdomain: 'test-program'
    )
  end
  let(:author) { create(:author, account:) }

  before do
    ActsAsTenant.current_tenant = account
    author

    create_editable_fields(account)
  end

  let(:fields) do
    EditableFieldsCollection.new(
      {
        value: EditableField.all
      }
    )
  end

  describe '.new' do
    describe 'takes a config of editables and builds a constant time accessible data structure from it' do
      xit 'creates top level keys with the name of the classes of the object given underscored' do
        expect(fields.collection.keys).to match_array %i[editable_field]
      end

      xit 'creates second level keys based on the label of the objects given' do
        expect(fields.collection[:editable_field][:value].keys).to match_array %w[field_with_text field_with_image]
      end

      xit 'creates a DataEditable entry for each instance given' do
        EditableField.all.each do |editable|
          expect(fields.collection[:editable_field][:value][editable.label]).to be_kind_of DataEditable
        end
      end
    end
  end

  describe '[]' do
    xit 'it fallsback to editable_field default first level key if it doesnt find the key' do
      field_id = EditableField.find_by_label('field_with_text').id
      target = fields['field_with_text']
      expect(target.instance.id).to eq field_id
    end

    xit 'raises a missing key error if it doesnt find the key' do
      missing_key = 'missing key'
      expect { fields[missing_key] }.to raise_error(KeyError)
    end
  end
end
