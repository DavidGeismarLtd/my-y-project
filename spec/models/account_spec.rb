# == Schema Information
#
# Table name: accounts
#
#  id                                                                        :bigint           not null, primary key
#  auto_sync                                                                 :boolean          default(FALSE), not null
#  b2b_only                                                                  :boolean          default(FALSE), not null
#  blocked                                                                   :boolean          default(FALSE), not null
#  catalog_mode                                                              :string           default("single"), not null
#  default_catalog_entity                                                    :string           default("product"), not null
#  demo_status                                                               :boolean          default(FALSE), not null
#  domain                                                                    :string           default("yunoo.io")
#  email                                                                     :string
#  end_free_trial_date                                                       :date
#  entity_enabled                                                            :boolean          default(FALSE), not null
#  human_name                                                                :string
#  invoicing_service                                                         :string           default("stripe")
#  last_lms_sync_date                                                        :datetime
#  lms_sync_status                                                           :string           default("never_synced")
#  lms_type                                                                  :string
#  moodle_competencies_activated                                             :boolean          default(TRUE)
#  name                                                                      :string
#  payment_mode                                                              :string           default("test"), not null
#  payment_processor                                                         :string           default("stripe"), not null
#  rise_up_hmac_webhook_signature_secret_ciphertext                          :text
#  rise_up_session_groups_enabled                                            :boolean          default(FALSE)
#  rise_up_session_mode                                                      :string           default("session"), not null
#  riseup_cloud                                                              :string           default("aws")
#  riseup_mode                                                               :string           default("production")
#  self_register                                                             :boolean          default(FALSE), not null
#  sitemap_url                                                               :string
#  status                                                                    :string           default("created")
#  stripe_account_kind                                                       :string           default("connected")
#  stripe_account_mode                                                       :string           default("live")
#  stripe_active                                                             :boolean          default(FALSE), not null
#  stripe_checkout_custom_fields_company_configuration                       :jsonb
#  stripe_checkout_custom_fields_indidividual_configuration                  :jsonb
#  stripe_checkout_phone_number_collection                                   :boolean          default(FALSE)
#  stripe_checkout_ui_mode                                                   :string           default("hosted_page")
#  stripe_invoice_data                                                       :jsonb
#  stripe_payment_data                                                       :jsonb
#  subdomain                                                                 :string
#  subscription_active                                                       :boolean          default(FALSE), not null
#  sync_moodle_tenant                                                        :boolean          default(FALSE), not null
#  yunoo_subscription_model                                                  :string           default("tokens")
#  created_at                                                                :datetime         not null
#  updated_at                                                                :datetime         not null
#  account_owner_id                                                          :integer
#  individual_stripe_customer_portal_configuration_id                        :string
#  rise_up_company_id(ID of the Rise Up company associated with the account) :string
#  yunoo_google_analytics_measurement_id                                     :string
#  yunoo_google_tag_manager_container_id                                     :string
#
# Indexes
#
#  index_accounts_on_account_owner_id      (account_owner_id)
#  index_accounts_on_name                  (name) UNIQUE
#  index_accounts_on_rise_up_company_id    (rise_up_company_id) UNIQUE
#  index_accounts_on_subdomain_and_domain  (subdomain,domain) UNIQUE
#
require 'rails_helper'

RSpec.describe Account, type: :model do
  it 'should persist an account in DB' do
    expect { create(:account) }.to change { Account.count }.by(1)
  end

  context 'Given the account owns a Maglev site' do
    let(:account) { create(:account) }
    let!(:maglev_site) { create(:maglev_site, siteable: account) }

    context 'Given the acocunt subdomain changed' do
      subject { account.update(subdomain: 'awesome') }

      it 'should change the domain of the Maglev site' do
        expect { subject }.to change { maglev_site.reload.domain }.to('awesome.lvh.me')
      end
    end
  end
end
