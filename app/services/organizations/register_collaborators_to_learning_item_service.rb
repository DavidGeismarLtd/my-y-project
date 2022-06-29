module Organizations
  class RegisterCollaboratorsToLearningItemService < ApplicationService
    def initialize(organization_id:, organization_owner_id:, collaborator_ids:, product_id:, learning_item_global_id:, locale: 'fr')
      @organization_id = organization_id
      @organization_owner_id = organization_owner_id
      @collaborator_ids = collaborator_ids
      @product_id = product_id
      @learning_item_global_id = learning_item_global_id
    end

    def call
      @errors = []
      @successes = []
      @collaborator_ids.each do |collaborator_id|
        CreateAndRegisterCollaboratorToLearningItemService.call(
          organization_id: @organization_id,
          collaborator_id: collaborator_id,
          product_id: @product_id,
          learning_item_global_id: @learning_item_global_id
        )
        @successes.push(
          OpenStruct.new(
            collaborator: Collaborator.find(collaborator_id),
            learning_item: GlobalID::Locator.locate(@learning_item_global_id)
          )
        )
      rescue RegisterCollaboratorToLearningItemError => e
        @errors.push(e)
      end
      send_recap_email
    end

    def send_recap_email
      Organizations::RegisterCollaboratorsMailer.with(
        organization_owner: organization_owner,
        errors: @errors,
        successes: @successes
      ).recap.deliver
    end

    def organization_owner
      @organization_owner ||= User.find(@organization_owner_id)
    end
  end
end
