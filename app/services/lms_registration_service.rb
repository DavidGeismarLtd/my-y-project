class LmsRegistrationService
  def initialize(
    user_id:,
    session_ids:,
    group_ids:,
    product_ids:,
    user_locale:,
    payment_transaction_id:
  )
    @user_id = user_id
    @session_ids = session_ids
    @product_ids = product_ids
    @user_locale = user_locale
    @payment_transaction_id = payment_transaction_id
  end

  def perform
    LmsUserCreationService.new(
      user_id: @user_id,
      session_ids: @session_ids,
      group_ids: @group_ids,
      user_locale: @user_locale
    ).perform

    HandleProductsService.new(
      product_ids: @product_ids,
      user_id: @user_id,
      payment_transaction_id: @payment_transaction_id
    ).perform
  end
end
