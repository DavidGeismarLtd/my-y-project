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

  describe '#requested_resource' do
    let(:record) { create(:yunoo_path, account:) }
    context 'when the policy class is named DummyPolicy' do
      let(:user) { manager }
      it 'returns the correct resource name' do
        expect(policy.requested_resource).to eq 'dummy'
      end
    end
  end
end

# Additional tests for other policy classes if necessary
class AnotherDummyPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end
end

RSpec.describe AnotherDummyPolicy do
  include_context 'policy spec setup'

  describe '#requested_resource' do
    let(:record) { create(:yunoo_path, account:) }

    context 'when the policy class is named AnotherDummyPolicy' do
      let(:user) { manager }
      it 'returns the correct resource name' do
        policy = AnotherDummyPolicy.new(user, record)
        expect(policy.requested_resource).to eq 'another_dummy'
      end
    end
  end
end
