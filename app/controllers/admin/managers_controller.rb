# frozen_string_literal: true

module Admin
  # Admin controller for user
  class ManagersController < Admin::ApplicationController
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.

    def create
      manager = resource_class.new(resource_params)
      manager.username = manager.email
      authorize_resource(manager)
      # TODO: add error if email is wrong
      invite(manager)
    rescue ActiveRecord::RecordNotUnique => e
      # redirect back
      flash[:error] = I18n.t('activerecord.errors.models.manager.attributes.email.taken')
      redirect_to(
        new_admin_manager_path
      )
    end

    def invite(resource)
      Manager.invite!(resource_params)
      redirect_to(
        [namespace, resource],
        notice: translate_with_resource('create.success')
      )
    end
  end
end
