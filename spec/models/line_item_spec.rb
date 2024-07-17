# == Schema Information
#
# Table name: line_items
#
#  id                      :bigint           not null, primary key
#  currency                :string
#  description             :string
#  line_itemable_type      :string
#  quantity                :integer
#  total_without_tax_cents :integer
#  vat_rate                :decimal(, )
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  account_id              :bigint           not null
#  invoice_id              :bigint           not null
#  line_itemable_id        :bigint
#  product_id              :bigint
#
# Indexes
#
#  index_invoice_items_on_line_itemable  (line_itemable_type,line_itemable_id)
#  index_line_items_on_invoice_id        (invoice_id)
#  index_line_items_on_product_id        (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (product_id => products.id)
#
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
