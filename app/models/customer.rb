class Customer < User
  include Lms::User
  has_many :tickets, dependent: :nullify, foreign_key: 'user_id'
  has_many :registrations, dependent: :destroy, foreign_key: 'user_id'

  def lms_email_alias
    alias_key = "##{account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
    email_parts = email.split('@')
    "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  end
end
