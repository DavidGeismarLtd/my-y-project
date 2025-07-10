module PaystackValidations
  extend ActiveSupport::Concern

  # Allowed currencies when the payment processor is Paystack
  PAYSTACK_ALLOWED_CURRENCIES = %w[GHS NGN ZAR KES USD ZAR].freeze

  included do
    # Custom validation for currencies based on payment processor
    validate :validate_paystack_currencies, if: :payment_processor_paystack?
  end

  private

  # Custom validation method
  def validate_paystack_currencies
    invalid_currencies = currencies.where.not(code: PAYSTACK_ALLOWED_CURRENCIES)

    return unless invalid_currencies.exists?

    errors.add(:currencies, "are invalid for Paystack. Only #{PAYSTACK_ALLOWED_CURRENCIES.join(', ')} are allowed.")
  end
end
