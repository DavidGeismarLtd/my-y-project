# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
#  access_control_list          :jsonb
#  email                        :string           default(""), not null
#  encrypted_password           :string           default(""), not null
#  first_name                   :string
#  invitation_accepted_at       :datetime
#  invitation_created_at        :datetime
#  invitation_limit             :integer
#  invitation_sent_at           :datetime
#  invitation_token             :string
#  invitations_count            :integer          default(0)
#  invited_by_type              :string
#  last_name                    :string
#  lms_creation_status          :string
#  lms_data                     :jsonb            not null
#  lms_email                    :string
#  onboarding_tour_completed    :boolean          default(FALSE), not null
#  onboarding_tour_current_step :integer          default(0)
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  stripe_data                  :jsonb
#  tax_number                   :string
#  title                        :string
#  type                         :string           default("Customer")
#  uid                          :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#  invited_by_id                :bigint
#  lms_id                       :string
#  organization_id              :bigint
#  stripe_live_customer_id      :string
#  stripe_test_customer_id      :string
#
# Indexes
#
#  index_users_on_account_id                         (account_id)
#  index_users_on_email_and_account_id               (email,account_id) UNIQUE
#  index_users_on_invitation_token                   (invitation_token) UNIQUE
#  index_users_on_invited_by_id                      (invited_by_id)
#  index_users_on_invited_by_type_and_invited_by_id  (invited_by_type,invited_by_id)
#  index_users_on_lms_id_and_account_id              (lms_id,account_id) UNIQUE
#  index_users_on_organization_id                    (organization_id)
#  index_users_on_reset_password_token               (reset_password_token) UNIQUE
#
require 'rails_helper'

RSpec.describe User do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    user.email = email
  end

  describe 'associations' do
    it { should have_many(:user_roles).dependent(:destroy) }
    it { should have_many(:roles).through(:user_roles) }
  end

  describe 'invalid emails' do
    let(:email) { 'invalid_email' }

    it 'raises an error' do
      expect(user).to be_invalid
    end
  end

  # Testing the helper method for role checking
  describe '#has_role?' do
    let(:user) { create(:user) }
    let(:admin_role) { create(:role, name: 'Admin') }
    let(:customer_role) { create(:role, name: 'Customer') }

    before do
      create(:user_role, user:, role: admin_role)
    end

    it 'returns true if the user has the specified role' do
      expect(user.has_role?('Admin')).to be_truthy
    end

    it 'returns false if the user does not have the specified role' do
      expect(user.has_role?('Customer')).to be_falsy
    end
  end

  describe 'valid emails' do
    let(:email) { 'admin@admin' }

    it 'with no TLD' do
      expect(user).to be_valid
    end
  end
end
