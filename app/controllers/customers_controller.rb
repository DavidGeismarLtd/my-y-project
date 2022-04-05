class CustomersController < ApplicationController
  def show
    @accessible_registrations = current_user.registrations.access_status_granted
  end

  def destroy
    customer = User.find(params[:id])
    if customer
      authorize(customer)
      customer.destroy
      flash[:success] = I18n.t('customer.delete.success')
      redirect_to root_path
    end
  end

  def edit; end

  def update
    current_user.assign_attributes(customer_params)
    current_user.lms_email = current_user.email if current_user.email_changed? && current_user.registrations.blank?

    if current_user.save
      flash[:success] = I18n.t('views.customers.update.success')
      redirect_to profile_path
    else
      render :edit
    end
  end

  def customer_params
    params.require(:customer)
          .permit(
            :first_name,
            :last_name,
            :email
          )
  end
end
