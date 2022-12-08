class AddFieldToUserService < ApplicationService
  attr_accessor :account, :payment_transaction, :user

  CUSTOM_FIELD_CONFIG = {
    prestashop: [{
      custom_field_id: '#customFieldToAddId',
      retrieve_custom_field_value_proc: lambda { |context|
                                          context[:payment_transaction].stripe_checkout_session['customer']['address']['country']
                                        }
    }]
  }

  def initialize(account:, payment_transaction:, user:)
    self.account = account
    self.payment_transaction = payment_transaction
    self.user = user
    super()
  end

  def call
    return unless account_config

    user.add_custom_fields_on_lms(custom_fields_params)
  end

  private

  def custom_fields_params
    account_config.map do |custom_field_config|
      {
        'customFieldId' => custom_field_config[:custom_field_id],
        'value' => custom_field_config[:retrieve_custom_field_value_proc].call(context)
      }
    end.flatten
  end

  def context
    {
      user:,
      payment_transaction:,
      account:
    }
  end

  def account_config
    @account_config ||= CUSTOM_FIELD_CONFIG.with_indifferent_access[account.name]
  end
end
