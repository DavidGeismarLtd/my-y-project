# == Schema Information
#
# Table name: forced_revocation_links
#
#  id                        :bigint           not null, primary key
#  forced_revocation_date    :date
#  required_revocation_count :integer
#  status                    :string           default("unfullfilled")
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  organization_id           :bigint           not null
#  product_id                :bigint           not null
#  subscription_id           :bigint           not null
#
# Indexes
#
#  index_forced_revocation_links_on_account_id       (account_id)
#  index_forced_revocation_links_on_organization_id  (organization_id)
#  index_forced_revocation_links_on_product_id       (product_id)
#  index_forced_revocation_links_on_subscription_id  (subscription_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
# spec/models/forced_revocation_link_spec.rb
require 'rails_helper'

RSpec.describe ForcedRevocationLink, type: :model do
  it { should belong_to(:product) }
  it { should belong_to(:organization) }
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }

  it 'has a valid factory' do
    expect(build(:forced_revocation_link, account:)).to be_valid
  end

  describe 'status' do
    # it "is valid with status 'unfullfilled'" do
    #   expect(build(:forced_revocation_link, status: 'unfullfilled', account:)).to be_valid
    # end

    it "is valid with status 'fullfilled_by_manager'" do
      expect(build(:forced_revocation_link, status: 'fullfilled_by_manager', account:)).to be_valid
    end

    it "is valid with status 'auto_forced_fullfilled'" do
      expect(build(:forced_revocation_link, status: 'auto_forced_fullfilled', account:)).to be_valid
    end

    # it 'is invalid with any other status' do
    #   expect(build(:forced_revocation_link, status: 'invalid_status', account:)).not_to be_valid
    # end
  end
end
