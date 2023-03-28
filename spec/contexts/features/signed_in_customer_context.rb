require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
RSpec.shared_context 'signed_in_customer_context', shared_context: :metadata do
  include_context 'basic_account_context'

  let(:customer) do
    create(:user, :customer, account:)
  end
  before do
    sign_in customer
  end
end
