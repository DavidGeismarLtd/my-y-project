# == Schema Information
#
# Table name: tickets
#
#  id                 :bigint           not null, primary key
#  company_name       :string
#  contact_kind       :string
#  contact_level      :string
#  email              :string           not null
#  first_name         :string           not null
#  kind               :string
#  last_name          :string           not null
#  learners_count     :string
#  message            :string
#  phone_number       :string
#  status             :string           default("to_do")
#  themes_of_interest :text
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  product_id         :bigint
#  user_id            :bigint
#
# Indexes
#
#  index_tickets_on_account_id  (account_id)
#  index_tickets_on_product_id  (product_id)
#  index_tickets_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (user_id => users.id)
#
class Ticket < ApplicationRecord
  include Tenantable
  # associations
  belongs_to :product, optional: true
  belongs_to :customer, optional: true, foreign_key: 'user_id'
  # presenters for admin dashboard
  present_select_options(
    :kind,
    :contact_kind,
    :contact_level,
    :status,
    :learners_count
  )
  # enums
  enum contact_level: {
    bep_cap: 'bep_cap',
    bac: 'bac',
    bac_plus_two: 'bac_plus_two',
    bac_plus_three: 'bac_plus_three',
    bac_plus_four: 'bac_plus_four',
    bac_plus_five: 'bac_plus_five',
    sup_bac_plus_five: 'sup_bac_plus_five'
  }
  enum contact_kind: {
    current_employee: 'current_employee',
    job_seeker: 'job_seeker',
    company: 'company',
    student: 'student'
  }
  enum kind: {
    cpf_request: 'cpf_request',
    generic_request: 'generic_request',
    training_request: 'training_request'
  }, _prefix: :kind
  enum status: { to_do: 'to_do', doing: 'doing', done: 'done' }, _prefix: :status
  enum learners_count: { one: 'one', two_to_ten: 'two_to_ten', eleven_to_one_hundred: 'eleven_to_one_hundred',
                         more_than_one_hundred: 'more_than_one_hundred' }
  # validations
  validates :contact_level, :contact_kind, presence: true, if: ->(ticket) { ticket.kind_cpf_request? }
  validates :first_name, :last_name, :email, presence: true
  validates_length_of :message, minimum: 5, maximum: 500, if: ->(ticket) { ticket.kind_generic_request? }
  # scopes
  default_scope { order(created_at: :desc) }

  def full_name
    "#{first_name} #{last_name}"
  end

  def sent_at
    created_at.strftime('%d/%m/%Y at %H:%M:%S')
  end
end
