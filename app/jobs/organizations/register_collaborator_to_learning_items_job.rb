module Organizations
  class RegisterCollaboratorToLearningItemsJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(organization_id, user_id, collaborator_id, learning_item_global_product_ids)
      Organizations::RegisterCollaboratorToLearningItemsService.call(
        organization: Organization.find(organization_id),
        organization_owner: User.find(user_id),
        collaborator: User.find(collaborator_id),
        learning_item_global_product_ids: learning_item_global_product_ids,
        locale: I18n.locale
      )
    end
  end
end
