# frozen_string_literal: true

class User < ApplicationRecord
  after_create :create_sellsy_client
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  validates :first_name, :last_name, presence: true
  validates :password, :password_confirmation, presence: true, on: :create
  has_many :registrations
  def full_name
    "#{first_name} #{last_name}"
  end
end
