require 'rails_helper'

RSpec.shared_context 'signed_in_customer_context', shared_context: :metadata do
  let(:customer) do
    create(:user, :customer, account:)
  end
  before do
    sign_in customer
  end
end
