# == Schema Information
#
# Table name: access_histories
#
#  id                        :bigint           not null, primary key
#  rationale                 :string           not null
#  status                    :string           not null
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  forced_revocation_link_id :bigint
#  registration_id           :bigint           not null
#  stripe_event_id           :bigint
#
# Indexes
#
#  index_access_histories_on_account_id                 (account_id)
#  index_access_histories_on_forced_revocation_link_id  (forced_revocation_link_id)
#  index_access_histories_on_registration_id            (registration_id)
#  index_access_histories_on_stripe_event_id            (stripe_event_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (forced_revocation_link_id => forced_revocation_links.id)
#  fk_rails_...  (registration_id => registrations.id)
#  fk_rails_...  (stripe_event_id => stripe_events.id)
#
require 'rails_helper'

RSpec.describe AccessHistory, type: :model do
  describe 'associations' do
    it { should belong_to(:registration) }
    it { should belong_to(:stripe_event).optional }
  end

  # describe "enums" do
  #   it { should define_enum_for(:status).with_values(granted: 'granted', revoked: 'revoked').with_prefix(:status) }
  #   it { should define_enum_for(:rationale).with_values(credit_expiration: 'credit_expiration', credit_swap: 'credit_swap') }
  # end

  describe 'validations' do
    let(:account) { create(:account, :with_global_config) } # Assumes you have a FactoryBot factory defined for Account
    subject { create(:access_history, account:) } # Assumes you have a FactoryBot factory defined for AccessHistory

    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    it 'is not valid without a registration' do
      subject.registration = nil
      expect(subject).to_not be_valid
    end

    it 'is not valid without a status' do
      subject.status = nil
      expect(subject).to_not be_valid
    end

    it 'is not valid without a rationale' do
      subject.rationale = nil
      expect(subject).to_not be_valid
    end
  end
end
