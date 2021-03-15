class Ticket < ApplicationRecord
  enum status: { to_do: 'À traiter', doing: 'En cours', done: 'Traité' }, _prefix: :status
  belongs_to :program, optional: true
  belongs_to :user, optional: true
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true
  validates :message, presence: true
end
