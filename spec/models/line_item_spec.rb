# spec/models/line_item_spec.rb
require 'rails_helper'

RSpec.describe LineItem, type: :model do
  # Test associations
  it { should belong_to(:product) }
  it { should belong_to(:line_itemable) }

  describe 'validations' do
    subject { create(:line_item) }

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    it 'is not valid without a quantity' do
      subject.quantity = nil
      expect(subject).not_to be_valid
    end

    # Add more validation tests as necessary
  end

  # Test polymorphic association
  context 'with different line_itemable types' do
    it 'is valid as a line item of SomeModel' do
      line_item = create(:line_item, line_itemable: create(:some_model))
      expect(line_item).to be_valid
    end

    # Add tests for other line_itemable types if necessary
  end

  # Add any additional tests specific to the LineItem model
end
