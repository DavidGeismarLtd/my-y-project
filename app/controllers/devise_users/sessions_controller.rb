# frozen_string_literal: true

class DeviseUsers::SessionsController < Devise::SessionsController
  include DatalayerSupport

  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end
end
