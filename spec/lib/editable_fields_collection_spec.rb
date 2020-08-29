require 'rails_helper'
RSpec.describe EditableFieldsCollection do

  def create_categories
    create :category, :dpc
    create :category, :masterclass
    create :category, :university
  end

  def create_editable_fields

    create :editable_field, :with_text
    create :editable_field, :with_image
  end

  describe ".new" do
    describe 'takes a config of editables and builds a constant time accessible data structure from it' do
      before(:all) do
        create_categories
        create_editable_fields
      end

      let(:collection) {
        EditableFieldsCollection.new({
          description: Category.all,
          value: EditableField.all
        }).collection
      }
      it 'creates top level keys with the name of the classes of the object given underscored' do
        expect(collection.keys).to match_array %w( editable_field category)
      end

      it 'creates second level keys based on the label of the objects given' do
        expect(collection["editable_field"].keys).to match_array EditableField.all.pluck(:label)
        expect(collection["category"].keys).to match_array Category.all.map(&:label)
      end

      it 'creates a DataEditable entry for each instance given' do
        Category.all.each do |category|
          expect(collection["category"][category.label]).to be_kind_of DataEditable
        end
        EditableField.all.each do |editable|
          expect(collection["editable_field"][editable.label]).to be_kind_of DataEditable
        end
      end
    end
  end

end
