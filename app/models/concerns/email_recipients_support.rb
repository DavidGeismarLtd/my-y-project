# app/models/concerns/email_recipients_concern.rb
module EmailRecipientsSupport
  extend ActiveSupport::Concern

  EMAIL_REGEX = /\A[^@\s]+@[^@\s]+\z/.freeze
  MAX_RECIPIENTS = 3

  included do
    # If you want to ensure at least one is present, uncomment:
    # validates :email_recipients, presence: true

    validate :emails_count_within_limit
    validate :each_email_valid_format
  end

  # Returns an Array of up to MAX_RECIPIENTS cleaned addresses
  def email_recipients_list
    email_recipients.to_s
      .split(',')
      .map(&:strip)
      .reject(&:blank?)
      .first(MAX_RECIPIENTS)
  end

  # Accepts String (comma-separated) or Array, normalises & stores
  def email_recipients_list=(value)
    array = Array(value)
      .flat_map { |v| v.to_s.split(',') }
      .map(&:strip)
      .reject(&:blank?)
      .first(MAX_RECIPIENTS)

    self.email_recipients = array.join(', ')
  end

  private

  def emails_count_within_limit
    if email_recipients_list.size > MAX_RECIPIENTS
      errors.add(
        :email_recipients,
        "can have at most #{MAX_RECIPIENTS} addresses (got #{email_recipients_list.size})"
      )
    end
  end

  def each_email_valid_format
    email_recipients_list.each do |addr|
      next if addr =~ EMAIL_REGEX

      errors.add(
        :email_recipients,
        "`#{addr}` is not a valid email address"
      )
    end
  end
end
