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
    it { should have_one(:global_config).dependent(:destroy) }
    it { should have_one(:billing_detail).dependent(:destroy) }
    it { should have_one(:app_style).dependent(:destroy) }
    it { should have_one(:shop).dependent(:destroy) }
    it { should have_many(:products).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_paths).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_path_sessions).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_programs).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_courses).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_group_items).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_sessions).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_skills).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_custom_fields).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_groups).dependent(:destroy) }
    it { should have_many(:moodle_courses).dependent(:destroy) }
    it { should have_many(:invoices).dependent(:destroy) }
    it { should have_many(:authors).dependent(:destroy) }
    it { should have_many(:arguments).dependent(:destroy) }
    it { should have_many(:stripe_events).dependent(:destroy) }
    it { should have_many(:organization_credits).dependent(:destroy) }
    it { should have_many(:payment_transactions).dependent(:destroy) }
    it { should have_many(:organizations).dependent(:destroy) }
    it { should have_many(:testimonials).dependent(:destroy) }
    it { should have_many(:frequently_asked_questions).dependent(:destroy) }
    it { should have_many(:app_options_subscriptions).dependent(:destroy) }
    it { should have_many(:app_options) }
    it { should have_many(:registrations).dependent(:destroy) }
    it { should have_many(:pages).dependent(:destroy) }
    it { should have_many(:editable_fields).dependent(:destroy) }
    it { should have_many(:users).dependent(:destroy) }
    it { should have_many(:customers).dependent(:destroy) }
    it { should have_many(:managers).dependent(:destroy) }
    it { should have_many(:published_products).class_name('Product') }
  end
end
