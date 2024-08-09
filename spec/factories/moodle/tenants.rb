# == Schema Information
#
# Table name: moodle_tenants
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_moodle_tenants_on_account_id             (account_id)
#  index_moodle_tenants_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_moodle_tenants_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
FactoryBot.define do
  factory :moodle_tenant, class: 'Moodle::Tenant' do
    product { nil }
    organization { nil }
    expiration_datetime { '2024-02-02 16:08:26' }
    required_revocation_count { 1 }
  end
end
