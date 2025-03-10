# app/commands/registration_originator.rb
class RegistrationOriginator
  attr_reader :organization_credit, :registration_request,
              :training_budget_transaction, :subscription, :invoice

  def initialize(organization_credit: nil, registration_request: nil,
                 training_budget_transaction: nil, subscription: nil,
                 invoice: nil)
    @organization_credit = organization_credit
    @registration_request = registration_request
    @training_budget_transaction = training_budget_transaction
    @subscription = subscription
    @invoice = invoice

    validate_single_originator!
  end

  # Returns a hash that can be merged into registration parameters.
  def to_registration_params
    if organization_credit.present?
      { organization_credit_id: organization_credit.id }
    elsif registration_request.present?
      { registration_request_id: registration_request.id }
    elsif training_budget_transaction.present?
      { training_budget_transaction_id: training_budget_transaction.id }
    elsif subscription.present?
      { subscription_id: subscription.id }
    elsif invoice.present?
      { invoice_id: invoice.id }
    else
      {}
    end
  end

  private

  def validate_single_originator!
    originators = [organization_credit, registration_request,
                   training_budget_transaction, subscription, invoice].compact
    if originators.size > 1
      raise ArgumentError, 'Only one originator should be provided'
    end
  end
end
