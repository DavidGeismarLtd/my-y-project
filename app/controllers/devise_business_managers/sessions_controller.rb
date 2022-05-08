# frozen_string_literal: true

class DeviseBusinessManagers::SessionsController < Devise::SessionsController
  include DatalayerSupport
  after_action :current_or_guest_user, only: :create

  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end
end
