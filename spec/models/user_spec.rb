# == Schema Information
#
# Table name: users
#
#  id                           :bigint           not null, primary key
#  company                      :string
#  confirmation_sent_at         :datetime
#  confirmation_token           :string
#  confirmed_at                 :datetime
#  email                        :string           default(""), not null
#  email_recipient              :boolean          default(FALSE)
#  encrypted_password           :string           default(""), not null
#  first_name                   :string
#  guest                        :boolean          default(FALSE)
#  invitation_accepted_at       :datetime
#  invitation_created_at        :datetime
#  invitation_limit             :integer
#  invitation_sent_at           :datetime
#  invitation_token             :string
#  invitations_count            :integer          default(0)
#  invited_by_type              :string
#  last_name                    :string
#  learning_360_creation_status :string
#  lms_email                    :string
#  phone                        :string
#  provider                     :string
#  remember_created_at          :datetime
#  reset_password_sent_at       :datetime
#  reset_password_token         :string
#  role                         :string
#  type                         :string           default("Customer")
#  uid                          :string
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint
#  business_manager_id          :bigint
#  invited_by_id                :bigint
#  learning_360_id              :string
#  organization_id              :bigint
#  stripe_id                    :string
#
# Indexes
#
#  index_users_on_account_id                         (account_id)
#  index_users_on_business_manager_id                (business_manager_id)
#  index_users_on_confirmation_token                 (confirmation_token) UNIQUE
#  index_users_on_email_and_account_id               (email,account_id) UNIQUE
#  index_users_on_invitation_token                   (invitation_token) UNIQUE
#  index_users_on_invited_by_id                      (invited_by_id)
#  index_users_on_invited_by_type_and_invited_by_id  (invited_by_type,invited_by_id)
#  index_users_on_organization_id                    (organization_id)
#  index_users_on_reset_password_token               (reset_password_token) UNIQUE
#
require 'rails_helper'

RSpec.describe User do
  before { I18n.locale = :en }
  let!(:account) { create(:account, :with_global_config) }
  let!(:user) { FactoryBot.create(:user, account: account) }
  before { user.email = email }

  describe 'invalid emails' do
    let(:email) { 'invalid_email' }

    it 'raises an error' do
      expect(user).to be_invalid
    end
  end

  describe 'valid emails' do
    let(:email) { 'admin@admin' }

    it 'with no TLD' do
      expect(user).to be_valid
    end
  end
end
