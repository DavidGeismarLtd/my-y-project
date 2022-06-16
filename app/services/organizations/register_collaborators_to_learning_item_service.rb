module Organizations
  class RegisterCollaboratorsToLearningItemService < ApplicationService
    def initialize(organization_id:, organization_manager_id:, collaborator_ids:, product_id:, learning_item_global_id:, locale: 'fr')
      @organization_id = organization_id
      @organization_manager_id = organization_manager_id
      @collaborator_ids = collaborator_ids
      @product_id = product_id
      @learning_item_global_id = learning_item_global_id
    end

    def call
      @errors = []
      @collaborator_ids.each do |collaborator_id|
        CreateAndRegisterCollaboratorToLearningItemService.call(
          organization_id: @organization_id,
          collaborator_id: collaborator_id,
          product_id: @product_id,
          learning_item_global_id: @learning_item_global_id
        )
      rescue RegisterCollaboratorToLearningItemError => e
        @errors.push(e)
      end
      send_recap_email if @errors.present?
    end

    def send_recap_email
      Organizations::RegisterCollaboratorsMailer.with(
        organization_manager: organization_manager,
        errors: @errors
      ).recap.deliver
    end

    def organization_manager
      @organization_manager ||= User.find(@organization_manager_id)
    end
  end
end
