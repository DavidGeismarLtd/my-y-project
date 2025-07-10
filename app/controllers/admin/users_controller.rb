# frozen_string_literal: true

module Admin
  # Administration for users
  class UsersController < Admin::ApplicationController
    def create
      resource = resource_class.new(resource_params)
      authorize_resource(resource)
      # TODO: add error if email is wrong
      invite(resource)
    rescue ActiveRecord::RecordNotUnique => e
      # redirect back
      flash[:error] = I18n.t('activerecord.errors.models.user.attributes.email.taken')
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
