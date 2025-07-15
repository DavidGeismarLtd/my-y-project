module RiseUp
  class WaitingListRegistrationsController < RiseUp::BaseController
    def create 
      @product = Product.find(params[:product_id])
      
      # this should be moved to authorization policy
      authorize @product, :allow_registration_on_rise_up_waiting_list?
      if @product && @product.learning_item.is_a?(RiseUp::Training) && @product.allow_registration_on_rise_up_waiting_list?
        @regitration = Registration.new(
          product: Product.find(params[:product_id]),
          learning_item: @product.rise_up_training,
          user: current_user,
        )
        ActiveRecord::Base.transaction do
          @registration.save
          @registration.grant_access!(rationale: 'RiseUp Waiting list registration')
        end

        if @registration.persisted?
          flash[:notice] = t('rise_up.waiting_list_registrations.create.success')
          redirect_to thank_you_path(rationale: "rise_up_waiting_list_registration")
        end
      else
        flash[:alert] = t('rise_up.waiting_list_registrations.create.failure')
        redirect_to product_path(@product)
      end
    end

    private

    def find_or_create_user_on_lms
        ::LearningManagementSystems::RiseUp::FindOrCreateUserService.call(
          user: current_user,
        )
    end
  end
end