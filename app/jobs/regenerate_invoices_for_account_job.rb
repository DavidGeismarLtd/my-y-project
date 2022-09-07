class RegenerateInvoicesForAccountJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(account_id)
    account = Account.find(account_id)

    account.invoices.each do |invoice|
      next unless invoice.payment_transaction

      transaction_locale = invoice.payment_transaction.stripe_checkout_session.try(:[], 'metadata').try(:[],
                                                                                                        'user_locale')
      locale = transaction_locale || account.default_locale
      Mobility.with_locale locale do
        PdfCreationService.call(invoice, 'invoices/show.html.erb')
      end
    end
  end
end
