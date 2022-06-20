module Organizations
  class RegisterCollaboratorsToLearningItemJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(organization_id, user_id, collaborator_ids, product_id, learning_item_global_id)
      Organizations::RegisterCollaboratorsToLearningItemService.call(
        organization_id: organization_id,
        organization_manager_id: user_id,
        collaborator_ids: collaborator_ids,
        product_id: product_id,
        learning_item_global_id: learning_item_global_id,
        locale: I18n.locale
      )
    end
  end
end
