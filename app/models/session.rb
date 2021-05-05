# frozen_string_literal: true

class Session < ApplicationRecord
  acts_as_tenant(:account)
  include Lms::Session
  belongs_to :program
  belongs_to :account
  has_many :products, dependent: :nullify, as: :item
  has_and_belongs_to_many :arguments
  has_many :registrations
  store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit
  scope :future, -> { where('(lms_data::jsonb->> ?) > ?', 'startDate', Time.now) }
  scope :future_end_date, -> { where('(lms_data::jsonb->> ?) > ?', 'endDate', Time.now) }
  scope :passed, -> { where('(lms_data::jsonb->> ?) < ?', 'startDate', Time.now) }
  scope :unlimited_user, -> { where('lms_data @> ?', '{"hasUserLimit": false}') }
  scope :open_for_new_registrations, -> { future }
  scope :with_product, -> { joins(:products) }
  delegate :image_cover, to: :program
  def title
    "Session - #{Date.parse(startDate).strftime('%d/%m/%Y')} - #{Date.parse(endDate).strftime('%d/%m/%Y')} - #{program.title}"
  end

  def price_in_euros
    active_product&.price_in_euros || program.price_in_euros
  end

  # session product or program product as default
  def active_product
    products&.last || program.active_product
  end

  def open_for_new_registrations?
    !passed? && (unlimited_user? || !full?) && active_product
  end

  def passed?
    Date.today > Date.parse(endDate)
  end

  def future?
    Date.today < Date.parse(endDate)
  end

  def unlimited_user?
    !hasUserLimit
  end

  def full?
    session_users = current_tenant.lms_client.retrieve_program_session_users(_id)
    session_users.count > userLimit
  end

  # useful for session automatic creation
  class << self
    def create_with_360(program:, start_date:, end_date:)
      response = current_tenant.lms_client.create_session(
        program.lms_data['_id'],
        {
          startDate: start_date.iso8601,
          endDate: end_date.iso8601,
          'tutors[]' => [program.author.email]
        }
      )
      if response['status'] == 'session_created'
        create(
          program: program,
          lms_data: current_tenant.lms_client.get_session(response['_id'])
        )
      else
        Sentry.capture_message(response['error'])
      end
    end
  end
end
