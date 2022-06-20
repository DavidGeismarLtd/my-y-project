# frozen_string_literal: true

module Organizations
  class RegisterCollaboratorToLearningItemError < StandardError
    attr_accessor :collaborator, :learning_item

    def initialize(msg = 'An error happened', collaborator, learning_item, product)
      @collaborator = collaborator
      @learning_item = learning_item
      @product = product
      super(msg)
    end
  end

  class RegisterCollaboratorToLearningItemService < ApplicationService
    def initialize(collaborator_id:, learning_item_global_id:, product_id:, organization_id:)
      @collaborator_id = collaborator_id
      @learning_item_global_id = learning_item_global_id
      @product_id = product_id
      @organization_id = organization_id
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
      if registration.persisted?
        OrganizationChannel.broadcast_to(
          organization,
          budget_spent_cents: registration&.training_budget_transaction&.total_cents
        )

        OrganizationChannel.broadcast_to(
          Organization.first,
          budget_spent_cents: Registration.last&.training_budget_transaction&.total_cents
        )
        # ActionCable.server.broadcast 'organization_channel_1',
        #                              budget_spent_cents: Registration.last&.training_budget_transaction&.total_cents
      end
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

    def organization
      @organization ||= Organization.find(@organization_id)
    end

    def product
      @product ||= Product.find(@product_id)
    end

    def collaborator
      @collaborator ||= User.find(@collaborator_id)
    end

    def learning_item
      @learning_item ||= GlobalID::Locator.locate @learning_item_global_id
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
        product_id: @product_id,
        organization_id: @organization_id,
        learning_item_global_id: @learning_item_global_id,
        collaborator_id: @collaborator_id
      )
    end
  end
end
