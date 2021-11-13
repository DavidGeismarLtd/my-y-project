# == Schema Information
#
# Table name: tickets
#
#  id         :bigint           not null, primary key
#  email      :string
#  first_name :string
#  last_name  :string
#  message    :string
#  status     :string           default(NULL)
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint
#  program_id :bigint
#  user_id    :bigint
#
# Indexes
#
#  index_tickets_on_account_id  (account_id)
#  index_tickets_on_program_id  (program_id)
#  index_tickets_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (program_id => programs.id)
#  fk_rails_...  (user_id => users.id)
#
class Ticket < ApplicationRecord
  acts_as_tenant(:account)
  enum status: { to_do: 'À traiter', doing: 'En cours', done: 'Traité' }, _prefix: :status
  belongs_to :program, optional: true
  belongs_to :account
  belongs_to :customer, optional: true, foreign_key: 'user_id'
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true
  validates :message, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end
end
