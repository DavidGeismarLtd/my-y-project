# == Schema Information
#
# Table name: magic_forms_form_results
#
#  id                   :bigint           not null, primary key
#  current_step         :string
#  data                 :jsonb            not null
#  form_resultable_type :string
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  form_id              :bigint
#  form_resultable_id   :bigint
#  session_id           :string           not null
#
# Indexes
#
#  index_form_results_on_form_resultable         (form_resultable_type,form_resultable_id)
#  index_magic_forms_form_results_on_account_id  (account_id)
#  index_magic_forms_form_results_on_form_id     (form_id)
#  index_magic_forms_form_results_on_session_id  (session_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (form_id => magic_forms_forms.id)
#
module MagicForms
  class FormResult < ApplicationRecord
    include Tenantable
    belongs_to :form_resultable, polymorphic: true, optional: true
    belongs_to :form, optional: true
    validates :session_id, presence: true
    validates :data, presence: true
    def self.table_name_prefix
      'magic_forms_'
    end
  end
end
