module Organizations
  class RegisterCollaboratorToLearningItemsService < ApplicationService
    def initialize(organization_id:, organization_manager_id:, collaborator_id:, learning_item_global_product_ids:, locale: 'fr')
      @organization_id = organization_id
      @organization_manager_id = organization_manager_id
      @collaborator_id = collaborator_id
      @learning_item_global_product_ids = learning_item_global_product_ids
    end

    def call
      @errors = []
      @learning_item_global_product_ids.each do |learning_item_global_ids_product_ids|
        learning_item_global_id, product_id = learning_item_global_ids_product_ids.split('-')
        RegisterCollaboratorToLearningItemService.call(
          organization_id: @organization_id,
          collaborator_id: @collaborator_id,
          product_id: product_id,
          learning_item_global_id: learning_item_global_id
        )
      rescue ActiveRecord::RecordInvalid, Exceptions::FindOrCreateCollaboratorOn360ServiceError, Exceptions::InsufficientCreditErrorForOperation,
             Exceptions::RegisterLearnerToLearningItemError => e
        @errors.push(
          build_error(e)
        )
      end
      if @errors.present?
        Organizations::RegisterCollaboratorsMailer.with(
          organization_manager: User.find(@organization_manager_id),
          collaborators_with_errors: @errors
        ).recap.deliver
      end
    end

    def build_error(exception)
      if exception.is_a?(ActiveRecord::RecordInvalid)
        base_params = {
          collaborator: exception.record.user,
          message: exception.message,
          learning_item: exception.record.learning_item
        }
      else
        base_params = {
          collaborator: exception.collaborator,
          message: exception.message
        }
        return base_params unless exception.respond_to?(:learning_item)

        base_params.merge!(
          learning_item: exception.learning_item
        )
      end
      base_params
    end
  end
end
