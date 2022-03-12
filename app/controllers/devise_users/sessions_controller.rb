# frozen_string_literal: true

class DeviseUsers::SessionsController < Devise::SessionsController
  include DatalayerSupport
  after_action :set_datalayer, only: :create
  after_action :current_or_guest_user, only: :create
  after_action :set_datalayer, only: :create

  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end

  def datalayer_params
    { event: 'sign_in' }
  end
end
