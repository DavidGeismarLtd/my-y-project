# frozen_string_literal: true

class Session < ApplicationRecord
  include Lms::Session
  belongs_to :program
  belongs_to :group, optional: true
  has_many :registrations
  has_and_belongs_to_many :arguments
  has_and_belongs_to_many :groups
  def open_for_new_registrations?
    !passed? && (unlimited_user? || !full?)
  end

  def passed?
    end_date_passed?
  end

  def end_date_passed?
    Date.today > Date.parse(lms_data['endDate'])
  end

  def start_date_passed?
    Date.today > start_date
  end

  def full?
    session_users = LMS_CLIENT.retrieve_program_session_users(lms_data['_id'])
    session_users.count > lms_data['userLimit']
  end

  def start_date
    Date.parse(lms_data['startDate'])
  end

  def end_date
    Date.parse(lms_data['endDate'])
  end

  # si pas de limite d'utilisateur la session est gratuite
  # def free?
  #   lms_data['hasUserLimit']
  # end

  def unlimited_user?
    !lms_data['hasUserLimit']
  end
end
