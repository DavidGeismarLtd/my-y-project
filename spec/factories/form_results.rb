# == Schema Information
#
# Table name: form_results
#
#  id         :bigint           not null, primary key
#  data       :jsonb
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  form_id    :bigint           not null
#
# Indexes
#
#  index_form_results_on_account_id  (account_id)
#  index_form_results_on_form_id     (form_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (form_id => forms.id)
#
FactoryBot.define do
  factory :form_result do
    form { nil }
    data { "" }
  end
end
