# == Schema Information
#
# Table name: form_results
#
#  id           :bigint           not null, primary key
#  current_step :string
#  data         :jsonb
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  account_id   :bigint           not null
#  form_id      :bigint
#  session_id   :string
#
# Indexes
#
#  index_form_results_on_account_id  (account_id)
#  index_form_results_on_form_id     (form_id)
#  index_form_results_on_session_id  (session_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (form_id => forms.id)
#
class FormResult < ApplicationRecord
  include Tenantable
  belongs_to :form, optional: true
  validates :session_id, presence: true
  validates :data, presence: true
end
