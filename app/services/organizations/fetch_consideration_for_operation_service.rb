module Organizations
  # either returns a credit
  # either returns a trainingbudgettransaction
  # either returns true if free prouduct
  # raises an error if no consideration
  class FetchConsiderationForOperationService < ApplicationService
    attr_accessor(
      :product,
      :organization,
      :collaborator,
      :learning_item
    )

    def initialize(product:, organization:, collaborator:, learning_item:)
      self.product = product
      self.organization = organization
      self.collaborator = collaborator
      self.learning_item = learning_item
      super()
    end

    def call
      return {} if product.acquisition_mode_free?

      if can_spend_budget_on_product?
        return {
          training_budget_transaction:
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

    def can_spend_budget_on_product?
      organization.management_mode_budget? &&
        (organization.training_budget_total_cents > 0) &&
        (product.default_price_without_tax_cents > 0) &&
        (organization.training_budget_total_cents >= product.default_price_without_tax_cents)
    end

    def valid_organization_credit
      @valid_organization_credit ||= find_credit_for_product || find_universal_credit
    end

    def find_universal_credit
      OrganizationCredit.find_by(
        account: organization.account,
        organization:,
        status: 'valid',
        kind: 'universal'
      )
    end

    def find_credit_for_product
      OrganizationCredit.find_by(
        account: organization.account,
        organization:,
        status: 'valid',
        kind: 'product',
        product:
      )
    end

    def training_budget_transaction
      TrainingBudgetTransaction.create!(
        total_cents: - product.default_price_without_tax_cents,
        organization:,
        account: organization.account
      )
    end
  end
end
