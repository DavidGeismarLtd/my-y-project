# frozen_string_literal: true

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  validates :first_name, :last_name, :accepted_legal_notice_at, presence: true
  validates :password, :password_confirmation, presence: true, on: :create
  has_many :invoices, dependent: :nullify
  has_one :address, dependent: :destroy
  has_many :registrations

  def full_name
    "#{first_name} #{last_name}"
  end
end
