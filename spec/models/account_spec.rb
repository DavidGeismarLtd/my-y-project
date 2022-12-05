# == Schema Information
#
# Table name: accounts
#
#  id                                    :bigint           not null, primary key
#  auto_sync                             :boolean          default(FALSE)
#  domain                                :string           default("yunoo.io")
#  email                                 :string
#  human_name                            :string
#  name                                  :string
#  sitemap_url                           :string
#  status                                :string           default("created")
#  stripe_account_mode                   :string           default("live")
#  stripe_payment_mode                   :string           default("test")
#  subdomain                             :string
#  created_at                            :datetime         not null
#  updated_at                            :datetime         not null
#  account_owner_id                      :integer
#  yunoo_google_analytics_measurement_id :string
#  yunoo_google_tag_manager_container_id :string
#
# Indexes
#
#  index_accounts_on_account_owner_id      (account_owner_id)
#  index_accounts_on_subdomain_and_domain  (subdomain,domain) UNIQUE
#
require 'rails_helper'

RSpec.describe Account, type: :model do
  describe 'Associations' do
    it { should belong_to(:account_owner).class_name('AccountOwner').with_foreign_key('account_owner_id').optional }
  end
end
