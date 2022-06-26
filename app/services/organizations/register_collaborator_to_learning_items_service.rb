module Organizations
  class RegisterCollaboratorToLearningItemsService < ApplicationService
    # learning_item_global_ids_product_ids
    # ["%{learning_item_global_id}-%{product_id}"]
    def initialize(
      organization_id:,
      organization_owner_id:,
      collaborator_id:, learning_item_global_product_ids:, locale: 'fr'
    )
      @organization_id = organization_id
      @organization_owner_id = organization_owner_id
      @collaborator_id = collaborator_id
      @learning_item_global_product_ids = learning_item_global_product_ids
      super()
    end

    def call
      @errors = []
      @learning_item_global_product_ids.each do |learning_item_global_ids_product_ids|
        learning_item_global_id, product_id = learning_item_global_ids_product_ids.split('-')
        register_collaborator_to_learning_item(product_id, learning_item_global_id)
      rescue ::Organizations::RegisterCollaboratorToLearningItemError => e
        @errors.push(e)
      end
      send_recap_email if @errors.present?
    end

    private

    def register_collaborator_to_learning_item(product_id, learning_item_global_id)
      CreateAndRegisterCollaboratorToLearningItemService.call(
        organization_id: @organization_id,
        collaborator_id: @collaborator_id,
        product_id: product_id,
        learning_item_global_id: learning_item_global_id
      )
    end

    def send_recap_email
      Organizations::RegisterCollaboratorsMailer.with(
        organization_owner: organization_owner,
        errors: @errors
      ).recap.deliver
    end

    def organization_owner
      @organization_owner ||= User.find(@organization_owner_id)
    end
  end
end
