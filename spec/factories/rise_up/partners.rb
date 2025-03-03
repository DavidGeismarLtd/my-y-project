# == Schema Information
#
# Table name: rise_up_partners
#
#  id         :bigint           not null, primary key
#  color      :string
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
#  index_rise_up_partners_on_account_id             (account_id)
#  index_rise_up_partners_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
FactoryBot.define do
  factory :rise_up_partner, class: 'RiseUp::Partner' do
    slug { "MyString" }
    account_id { "" }
    lms_id { "MyString" }
    color { "MyString" }
  end
end
