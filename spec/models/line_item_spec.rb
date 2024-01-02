# spec/models/line_item_spec.rb
require 'rails_helper'

RSpec.describe LineItem, type: :model do
  let(:product) { create(:product, account:) }
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:billable) { create(:user, :customer, account:) }
  # Test associations
  it { should belong_to(:product) }
  it { should belong_to(:line_itemable) }

  describe 'validations' do
    subject do
      create(:line_item, product:, account:, line_itemable: create(:quote, account:, billable:, user: billable))
    end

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
      line_item = create(:line_item, product:, account:,
                                     line_itemable: create(:quote, account:, billable:, user: billable))
      expect(line_item).to be_valid
    end

    # Add tests for other line_itemable types if necessary
  end

  # Add any additional tests specific to the LineItem model
end
