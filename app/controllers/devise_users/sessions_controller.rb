# frozen_string_literal: true

class DeviseUsers::SessionsController < Devise::SessionsController
  after_action :current_or_guest_user, only: :create
  after_action :set_datalayer, only: :create

  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end

  def set_datalayer
    @datalayer.push({
                      event: 'sign_in',
                      user_id: current_user.id
                    })
  end
end
