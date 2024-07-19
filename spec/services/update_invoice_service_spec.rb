require 'rails_helper'
# to do
RSpec.describe UpdateInvoiceService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    it 'should regernerate the invoice with the data from the payment transaction' do
    end
  end
end
