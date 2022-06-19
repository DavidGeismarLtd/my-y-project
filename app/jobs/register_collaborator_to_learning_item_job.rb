class RegisterCollaboratorToLearningItemsJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(_user_id, _session_ids, _payment_transaction_id, _user_locale)
    Organizations::RegisterCollaboratorToLearningItemsService.call(
      organization_id: params[:organization_id],
      organization_manager_id: current_user.id,
      collaborator_id: register_collaborator_to_learning_items_params[:collaborator_id],
      learning_item_global_product_ids: register_collaborator_to_learning_items_params[:learning_item_global_product_ids],
      locale: I18n.locale
    )
  end
end
