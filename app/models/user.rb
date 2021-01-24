# frozen_string_literal: true

class User < ApplicationRecord
  after_create :create_sellsy_client
  devise :invitable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable
  validates :first_name, :last_name, presence: true
  validates :password, :password_confirmation, presence: true, on: :create
  has_many :invoices, dependent: :nullify
  has_one :address, dependent: :destroy
  has_many :registrations
  has_many :legal_notice_acceptances, dependent: :destroy

  def full_name
    "#{first_name} #{last_name}"
  end

  def current_legal_notice_acceptance
    legal_notice_acceptances.last
  end

  private

  def create_sellsy_client
    Sellsy::ClientFromUser.perform(self)
  rescue StandardError => e
    Rails.logger.error 'Failed to create Sellsy Client'
    Sentry.capture_exception(e)
  end
end
