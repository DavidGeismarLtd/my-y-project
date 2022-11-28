class AddFieldToUserService
  attr_accessor :account, :payment_transaction, :user
  CUSTOM_FIELD_CONFIG = {
    prestashop: [{
      custom_field_id: '#customFieldToAddId',
      retrieve_custom_field_value_proc: ->(context) { context[:payment_transaction].stripe_checkout_session["customer"]["address"]["country"] }
    }]
  }


  def initialize(account, payment_transaction, user)
    self.account = account
    self.payment_transaction = payment_transaction
    self.user = user
    super()
  end

  def call
    user.add_add_custom_fields_on_lms(custom_fields_params)
  end

  private

  def custom_fields_params
    account_config.map do |custom_field_config|
      {
        'customFieldId' => account_config[:custom_field_id],
        'value' => account_config[:retrieve_custom_field_value_proc].call(context)
      }
    end
  end

  def context
    {
      user: user,
      payment_transaction: payment_transaction,
      account: account
    }
  end

  def account_config
    CUSTOM_FIELD_CONFIG[account.name]
  end
end
