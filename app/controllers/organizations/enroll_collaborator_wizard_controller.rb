module Organizations
  class EnrollCollaboratorWizardController < ApplicationController
    include Organizations::EnrollmentWizardSupport
    helper_method(
      :collaborator,
      :valid_credits,
      :expected_learning_items_for_enrollment,
      :expected_budget_expenditure,
      :expected_products_for_enrollment,
      :learning_item_global_product_ids,
      :learning_items_products
    )
    def select_learning_items
      render(
        layout: '/organizations/enroll_collaborator_wizard/modal'
      )
    end

    def register_to_learning_items
      authorize organization
      register_collaborator_to_learning_item_job
    end

    def validate_assignations
      return head(:payment_required) unless enough_consideration_for_operation?
    end

    private

    def enough_consideration_for_operation?
      EnrollCollaboratorWizard::CheckConsiderationForOperationService.call(
        products: demanded_products_for_enrollment,
        organization: organization
      )
    end

    def learning_item_global_product_ids
      @learning_item_global_product_ids ||= params[:learning_item_global_product_ids]
    end

    def learning_items_products
      learning_item_global_product_ids.map do |learning_item_global_product_id|
        learning_item_global_id, product_id = learning_item_global_product_id.split('-')

        [
          GlobalID::Locator.locate(learning_item_global_id),
          Product.find(product_id).decorate
        ]
      end
    end

    def register_collaborator_to_learning_items_params
      params
        .permit(
          :collaborator_id,
          :organization_id,
          learning_item_global_product_ids: []
        )
    end

    def register_collaborator_to_learning_item_job
      Organizations::RegisterCollaboratorToLearningItemsJob.perform_later(
        register_collaborator_to_learning_items_params[:organization_id],
        current_user.id,
        register_collaborator_to_learning_items_params[:collaborator_id],
        register_collaborator_to_learning_items_params[:learning_item_global_product_ids]
      )
    end

    def valid_credits
      @valid_credits ||= organization.valid_credits
    end

    def collaborator
      @collaborator ||= Collaborator.find(params[:collaborator_id])
    end

    def expected_credit_expenditure_count
      # TODO
    end

    def expected_budget_expenditure
      @expected_budget_expenditure ||= expected_products_for_enrollment.reduce(0) do |total, product|
        if product.stripe_checkout_mode_free?
          total + 0
        else
          total + product.price_without_tax_cents
        end
      end
    end

    def expected_products_for_enrollment
      @expected_products_for_enrollment ||= Product.where(id: demanded_product_ids_for_enrollment)
    end

    def demanded_product_ids_for_enrollment
      @demanded_product_ids_for_enrollment ||= params['learning_item_global_product_ids'].map do |learning_item_global_id_product_id|
        learning_item_global_id_product_id.split('-').last
      end
    end

    def demanded_products_for_enrollment
      @demanded_products_for_enrollment ||= Product.where(id: demanded_product_ids_for_enrollment)
    end

    def expected_learning_items_for_enrollment
      @expected_learning_items_for_enrollment ||= GlobalID::Locator.locate_many expected_learning_item_ids_for_enrollment
    end

    def expected_learning_item_ids_for_enrollment
      @expected_learning_item_ids_for_enrollment ||= params['learning_item_global_product_ids'].map do |learning_item_global_id_product_id|
        learning_item_global_id_product_id.split('-').last
      end
    end

    def prepend_view_paths
      prepend_view_path 'app/views/organizations/enroll_colaborator_wizard'
    end
  end
end
