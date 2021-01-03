# frozen_string_literal: true

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  validates :first_name, :last_name, presence: true
  validates :password, :password_confirmation, presence: true, on: :create
  has_many :invoices, dependent: :nullify
  has_one :address, dependent: :destroy
  has_many :registrations
  has_many :legal_notice_acceptances

  def full_name
    "#{first_name} #{last_name}"
  end

  def current_legal_notice_acceptance
    legal_notice_acceptances.last
  end
end
