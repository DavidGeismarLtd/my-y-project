module Organizations
  # either returns a credit
  # either returns a trainingbudgettransaction
  # either returns true if free prouduct
  # raises an error if no consideration
  class FetchConsiderationForOperationService < ApplicationService
    def initialize(product_id:, organization_id:, collaborator_id:, learning_item_global_id:)
      @product_id = product_id
      @organization_id = organization_id
      @collaborator_id = collaborator_id
      @learning_item_global_id = learning_item_global_id
      super()
    end

    def call
      return {} if product.stripe_checkout_mode_free?

      if organization.training_budget_total_cents >= product.price_cents
        return {
          training_budget_transaction: training_budget_transaction
        }
      end

      if valid_organization_credit
        valid_organization_credit.update!(
          status: 'used',
          used_at: Time.now
        )
        return {
          organization_credit: valid_organization_credit
        }
      end

      raise Exceptions::InsufficientCreditOrBudgetErrorForOperation.new(
        I18n.t('errors.unsufficient_credit_or_budget'),
        collaborator,
        learning_item
      )
    end

    private

    def valid_organization_credit
      @valid_organization_credit ||= OrganizationCredit.find_by(
        account: organization.account,
        organization_id: @organization_id,
        status: 'valid',
        product_id: @product_id
      )
    end

    def training_budget_transaction
      TrainingBudgetTransaction.create!(
        total_cents: - product.price_cents,
        organization: organization,
        account: organization.account
      )
    end

    def product
      @product ||= Product.find(@product_id)
    end

    def organization
      @organization = Organization.find(@organization_id)
    end

    def collaborator
      @collaborator ||= Collaborator.find(@collaborator_id)
    end

    def learning_item
      @learning_item ||= GlobalID::Locator.locate(@learning_item_global_id)
    end
  end
end
