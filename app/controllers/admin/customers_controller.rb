# frozen_string_literal: true

module Admin
  # Admin controller for user
  class CustomersController < Admin::ApplicationController
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.

    def create
      resource = resource_class.new(resource_params)
      authorize_resource(resource)
      if valid_email(resource.email)
        User.invite!(resource_params)
        redirect_to(
          [namespace, resource],
          notice: translate_with_resource('create.success')
        )
      else
        resource.errors.add(
          :base,
          I18n.t('admin.users.errors.invalid_email')
        )
        render :new, locals: {
          page: Administrate::Page::Form.new(
            dashboard,
            resource
          )
        }
      end
    end

    def scoped_resource
      resource_class.includes(:account).where(guest: false)
    end

    def valid_email(email)
      email.match(Devise.email_regexp)
    end

    # def valid_action?(name, resource = resource_class)
    #   %w[destroy new].exclude?(name.to_s) && super
    # end
  end
end
