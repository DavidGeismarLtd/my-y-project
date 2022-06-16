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
    end

    def call
      ActiveRecord::Base.transaction do
        registration = Registration.new(
          registration_params
        )
        registration.access_status = 'granted'
        registration.granted_at = DateTime.now
        if registration.save! && valid_organization_credit
          valid_organization_credit.update!(
            status: 'used',
            used_at: Time.now
          )
        end
        registration.add_user_to_learning_item_on_lms
      end
    rescue ActiveRecord::RecordInvalid, Exceptions::FindOrCreateCollaboratorOn360ServiceError, Exceptions::InsufficientCreditErrorForOperation,
           Exceptions::RegisterLearnerToLearningItemError => e
      raise RegisterCollaboratorToLearningItemError.new(
        e.message,
        collaborator,
        learning_item,
        product
      )
    end

    private

    # if valid_organization_credit is nil
    # it means the product is free
    def valid_organization_credit
      @valid_organization_credit ||= FetchValidCreditService.call(
        product_id: @product_id,
        organization_id: @organization_id,
        collaborator_id: @collaborator_id,
        learning_item_global_id: @learning_item_global_id
      )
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
        product: product,
        organization_credit: valid_organization_credit
      }
    end
  end
end
