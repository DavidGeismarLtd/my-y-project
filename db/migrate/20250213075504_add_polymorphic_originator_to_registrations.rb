class AddPolymorphicOriginatorToRegistrations < ActiveRecord::Migration[7.0]
  def change
      # Add the polymorphic reference
      add_reference :registrations, :originator, polymorphic: true, index: true

      Registration.find_each do |registration|
        if registration.organization_credit_id
          registration.update!(originator: OrganizationCredit.find_by(id: registration.organization_credit_id))
        elsif registration.registration_request_id
          registration.update!(originator: RegistrationRequest.find_by(id: registration.registration_request_id))
        elsif registration.training_budget_transaction_id
          registration.update!(originator: TrainingBudgetTransaction.find_by(id: registration.training_budget_transaction_id))
        elsif registration.subscription_id
          registration.update!(originator: Subscription.find_by(id: registration.subscription_id))
        elsif registration.invoice_id
          registration.update!(originator: Invoice.find_by(id: registration.invoice_id))
        end
      end
  end
end
