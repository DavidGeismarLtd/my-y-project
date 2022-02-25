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
