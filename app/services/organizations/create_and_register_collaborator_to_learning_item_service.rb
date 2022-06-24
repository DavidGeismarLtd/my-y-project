module Organizations
  class CreateAndRegisterCollaboratorToLearningItemService < ApplicationService
    def initialize(organization_id:, collaborator_id:, product_id:, learning_item_global_id:, locale: 'fr')
      @organization_id = organization_id
      @collaborator_id = collaborator_id
      @product_id = product_id
      @learning_item_global_id = learning_item_global_id
      @locale = locale
      @product_learning_item = [{
        learning_item_global_id: learning_item_global_id,
        product_id: product_id
      }]
    end

    def call
      ::LmsUserCreationService.call(
        user_id: @collaborator_id,
        group_ids: group_ids,
        locale: @locale
      )
      RegisterCollaboratorToLearningItemService.call(
        learning_item_global_id: @learning_item_global_id,
        product_id: @product_id,
        collaborator_id: @collaborator_id,
        organization_id: @organization_id
      )
    end

    private

    def group_ids
      @group_ids ||= FindGroupIdsAutomationsService.call(learning_item_global_ids: [@learning_item_global_id])
    end

    def collaborator
      @collaborator ||= Collaborator.find(@collaborator_id)
    end

    def learning_item
      @learning_item ||= GlobalID::Locator.locate(@learning_item_global_id)
    end

    def product
      @product ||= Product.find(@product_id)
    end
  end
end
