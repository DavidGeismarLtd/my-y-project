module Organizations
  module RegisterCollaboratorJobs
    extend ActiveSupport::Concern
    def register_collaborator_to_learning_items_params
      params
        .require(:register_collaborator_to_learning_items)
        .permit(
          :collaborator_id,
          learning_item_global_product_ids: []
        )
    end

    def register_collaborator_params
      params
        .require(:register_collaborators_to_learning_item)
        .permit(
          :learning_item_global_id,
          :product_id,
          collaborator_ids: []
        )
    end

    def register_collaborators_to_learning_item_job
      Organizations::RegisterCollaboratorsToLearningItemJob.perform_later(
        params[:organization_id],
        current_user.id,
        register_collaborator_params[:collaborator_ids],
        register_collaborator_params[:product_id],
        register_collaborator_params[:learning_item_global_id]
      )
    end

    def register_collaborator_to_learning_item_job
      Organizations::RegisterCollaboratorToLearningItemsJob.perform_later(
        params[:organization_id],
        current_user.id,
        register_collaborator_to_learning_items_params[:collaborator_id],
        register_collaborator_to_learning_items_params[:learning_item_global_product_ids]
      )
    end
  end
end
