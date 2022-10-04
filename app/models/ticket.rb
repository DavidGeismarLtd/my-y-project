# == Schema Information
#
# Table name: tickets
#
#  id                 :bigint           not null, primary key
#  company_name       :string
#  contact_kind       :string
#  contact_level      :string
#  email              :string
#  first_name         :string
#  kind               :string
#  last_name          :string
#  learners_count     :string
#  message            :string
#  phone_number       :string
#  status             :string           default("to_do")
#  themes_of_interest :text
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint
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
  acts_as_tenant(:account)
  belongs_to :product, optional: true
  belongs_to :account
  belongs_to :customer, optional: true, foreign_key: 'user_id'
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
    generic_request: 'generic_request'
  }, _prefix: :kind
  enum status: { to_do: 'to_do', doing: 'doing', done: 'done' }, _prefix: :status
  enum learners_count: { one: 'one', two_to_ten: 'two_to_ten', eleven_to_one_hundred: 'eleven_to_one_hundred',
                         more_than_one_hundred: 'more_than_one_hundred' }
  validates :contact_level, :contact_kind, presence: true, if: ->(ticket) { ticket.kind_cpf_request? }
  validates :first_name, :last_name, :email, presence: true
  validates_length_of :message, minimum: 5, maximum: 500, if: ->(ticket) { ticket.kind_generic_request? }
  default_scope { order(created_at: :desc) }

  def full_name
    "#{first_name} #{last_name}"
  end

  def sent_at
    created_at.strftime('%d/%m/%Y at %H:%M:%S')
  end

  def self.present_kind_select
    kinds.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.ticket.kinds.#{k}"
      end
    end
  end

  def self.present_contact_kind_select
    contact_kinds.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.ticket.contact_kinds.#{k}"
      end
    end
  end

  def self.present_contact_level_select
    contact_levels.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.ticket.contact_levels.#{k}"
      end
    end
  end

  def self.present_status_select
    statuses.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.ticket.statuses.#{k}"
      end
    end
  end

  def self.present_learners_count_select
    learners_counts.map do |k, _v|
      Translator.new(k) do |k|
        I18n.t "activerecord.attributes.ticket.learners_counts.#{k}"
      end
    end
  end
end
