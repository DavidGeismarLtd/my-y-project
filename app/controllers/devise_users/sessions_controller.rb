# frozen_string_literal: true

class DeviseUsers::SessionsController < Devise::RegistrationsController
  def new
    flash[:success] = I18n.t('stripe_account_created.success') if params[:from_redirection] == 'stripe'
    super
  end
end
