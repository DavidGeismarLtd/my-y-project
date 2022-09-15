module Organizations
  class EnrollCollaboratorsWizardController < ApplicationController
    include Organizations::EnrollmentWizardSupport
    helper_method(
      :learning_item,
      :product,
      :assignable_collaborators,
      :collaborators_to_enroll,
      :expected_budget_expenditure,
      :expected_credit_expenditure_count
    )
    def select_collaborators
      render(
        layout: '/organizations/enroll_collaborators_wizard/modal'
      )
    end

    def validate_assignations
      return head(:payment_required) unless enough_consideration_for_operation?
    end

    def register_to_learning_item
      authorize organization
      register_collaborators_to_learning_item_job
    end

    private

    def enough_consideration_for_operation?
      EnrollCollaboratorsWizard::CheckConsiderationForOperationService.call(
        collaborator_ids: params[:collaborator_ids],
        organization: organization,
        product: product
      )
    end

    def assignable_collaborators
      @assignable_collaborators ||= organization
                                    .collaborators
                                    .without_registrations
                                    .or(
                                      organization
                                        .collaborators
                                        .without_registration_to_learning_item(learning_item)
                                    ).distinct
    end

    def expected_credit_expenditure_count
      return @expected_credit_expenditure_count if @expected_credit_expenditure_count

      demanded_expenditure_count = collaborators_to_enroll.count
      valid_credits_for_product_count = organization.valid_credits_for(product).count
      @expected_credit_expenditure_count = valid_credits_for_product_count >= demanded_expenditure_count ? demanded_expenditure_count : valid_credits_for_product_count
    end

    def expected_budget_expenditure
      @expected_budget_expenditure ||= collaborators_to_enroll.count * product.price_without_tax_cents
    end

    def collaborators_to_enroll
      @collaborators_to_enroll ||= Collaborator.where(id: params[:collaborator_ids])
    end

    def product
      @product ||= Product.find(params[:product_id]).decorate
    end

    def learning_item
      @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
    end

    def register_collaborators_params
      params
        .permit(
          :organization_id,
          :learning_item_global_id,
          :product_id,
          collaborator_ids: []
        )
    end

    def register_collaborators_to_learning_item_job
      Organizations::RegisterCollaboratorsToLearningItemJob.perform_later(
        register_collaborators_params[:organization_id],
        current_user.id,
        register_collaborators_params[:collaborator_ids],
        register_collaborators_params[:product_id],
        register_collaborators_params[:learning_item_global_id]
      )
    end

    def prepend_view_paths
      prepend_view_path 'app/views/organizations/enroll_collaborators_wizard'
    end
  end
end
