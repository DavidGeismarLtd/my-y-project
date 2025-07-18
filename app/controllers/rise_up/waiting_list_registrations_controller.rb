module RiseUp
  class WaitingListRegistrationsController < ApplicationController
    skip_before_action :verify_authenticity_token, only: [:create]
    skip_before_action :authenticate_user!, only: [:create]
    def create
      # force storing location for after_sign_in_pat cause here request can be post (checkout with session)
      if current_user.nil?
        store_user_location!(checkout: checkout_params.first)
       return redirect_to identify_user_path
      end
      @product = Product.find(params[:product_id])
      # only for indiviual learners
      # this should be moved to authorization policy
      authorize @product, :allow_registration_on_rise_up_waiting_list?
      IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
        learner: current_user,
        locale: I18n.locale,
        products_learning_items:,
        rationale: 'rise_up_waiting_list_registration',
      )
      flash[:notice] = t('rise_up.waiting_list_registrations.create.success')
      redirect_to thank_you_path(rationale: "rise_up_waiting_list_registration", product_id: @product.id)
    end

    private


    # solely for B2C users
    def identify_user_path
      new_user_registration_path(identify_user_path_params)
    end


    def identify_user_path_params
      { checkout_type: 'direct', checkout_mode: 'rise_up_waiting_list' }
    end

    def products_learning_items
      [{
        product_id: @product.id,
        learning_item_global_id: @product.learning_item.to_global_id
      }]
    end

    def checkout_params
      return [] unless params[:checkout].present?

      [params[:checkout].permit(%i[product_id learning_item_global_id quantity]).to_h.symbolize_keys]
    end
  end
end