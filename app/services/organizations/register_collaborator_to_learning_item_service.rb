# frozen_string_literal: true

module Organizations
  class RegisterCollaboratorToLearningItemService < ApplicationService
    attr_accessor :collaborator, :learning_item, :product, :organization

    def initialize(collaborator:, learning_item:, product:, organization:)
      self.collaborator = collaborator
      self.learning_item = learning_item
      self.product = product
      self.organization = organization
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        process_registration!
      end
      broadcast!
    rescue ActiveRecord::RecordInvalid,
           Exceptions::FindOrCreateCollaboratorOn360ServiceError,
           Exceptions::InsufficientCreditOrBudgetErrorForOperation,
           Exceptions::RegisterLearnerToLearningItemError => e
      raise RegisterCollaboratorToLearningItemError.new(
        e.message,
        collaborator,
        learning_item,
        product
      )
    end

    private

    def broadcast!
      return unless registration.persisted? && registration.training_budget_transaction

      OrganizationChannel.broadcast_to(
        organization,
        budget_spent_cents: registration.training_budget_transaction.total_cents
      )
    end

    def process_registration!
      registration.access_status = 'granted'
      registration.granted_at = DateTime.now
      registration.save!
      registration.add_user_to_learning_item_on_lms
    end

    def registration
      @registration ||= Registration.new(
        registration_params
      )
    end

    def registration_params
      {
        account: collaborator.account,
        user: collaborator,
        learning_item: learning_item,
        product: product
      }.merge(
        consideration_for_operation
      )
    end

    def consideration_for_operation
      FetchConsiderationForOperationService.call(
        product: product,
        organization: organization,
        learning_item: learning_item,
        collaborator: collaborator
      )
    end
  end
end
