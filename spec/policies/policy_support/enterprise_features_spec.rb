require 'rails_helper'

class DummyPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end
end
RSpec.describe DummyPolicy do
  include_context 'policy spec setup'

  describe '#enterprise_features?' do
    let(:record) { create(:yunoo_path, account:) }
    let(:user) { customer }
    context 'when the account associated with the record has enterprise features' do
      before do
        allow(record.account).to receive(:has_enterprise_features).and_return(true)
      end

      it 'returns true' do
        expect(policy.enterprise_features?).to be true
      end
    end

    context 'when the account associated with the record does not have enterprise features' do
      before do
        allow(record.account).to receive(:has_enterprise_features).and_return(false)
      end

      it 'returns false' do
        expect(policy.enterprise_features?).to be false
      end
    end
  end
end
