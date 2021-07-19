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
