require 'rails_helper'

RSpec.describe UpdateInvoiceService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config) }
    it 'should regernerate the invoice with the data from the payment transaction' do
    end
  end
end
