class UnpublishProductsWithPassedSessionsService < ApplicationService
  def call
    target_products.find_each do |product|
      if product.program.open_for_registrations_session.blank?
        product.unpublish!
        ::ProductWithoutOpenForRegistrationSessionMailer.with(
          account_owner: product.account.account_owner,
          product: product
        ).alert.deliver
      end
    end
  end

  protected

  def target_products
    Product
      .with_program_unique_session_subscription_mode
      .published_in_at_least_one_language
      .from_auto_sync_accounts
  end
end
