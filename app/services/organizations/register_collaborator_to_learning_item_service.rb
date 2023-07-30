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

    def process_registration!
      registration.access_status = 'granted'
      registration.save!
      registration.grant_access!(rationale: 'learner_assigned_by_organization')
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
        learning_item:,
        product:,
        organization:
      }.merge(
        consideration_for_operation
      )
    end

    def consideration_for_operation
      FetchConsiderationForOperationService.call(
        product:,
        organization:,
        learning_item:,
        collaborator:
      )
    end
  end
end
