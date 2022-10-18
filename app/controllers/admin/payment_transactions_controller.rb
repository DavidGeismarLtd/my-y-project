module Admin
  class PaymentTransactionsController < Admin::ApplicationController
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.
    #
    # def update
    #   super
    #   send_foo_updated_email(requested_resource)
    # end

    def regenerate_invoice
      InvoiceCreationJob.perform_later(
        current_tenant.stripe_account['id'],
        params[:payment_transaction_id]
      )
      redirect_to(
        admin_payment_transaction_path(params[:payment_transaction_id]),
        notice: I18n.t('admin.payment_transactions.regenerate_invoice.success')
      )
    end
    # def create
    #   resource = resource_class.new(resource_params)
    #   authorize_resource(resource)
    #
    #   if resource.save
    #     unless resource.user.learning_360_id
    #       resource.user.find_or_create_on_360(resource.account.default_locale,
    #                                           resource.session.all_group_automations)
    #     end
    #     resource.add_user_to_session
    #     resource.add_user_to_group
    #     redirect_to(
    #       [namespace, resource],
    #       notice: translate_with_resource('create.success')
    #     )
    #   else
    #     render :new, locals: {
    #       page: Administrate::Page::Form.new(
    #         dashboard,
    #         resource
    #       )
    #     }
    #   end
    # end
    #
    # def destroy
    #   if requested_resource.destroy
    #     requested_resource.remove_user_from_session
    #     flash[:notice] = translate_with_resource(
    #       'destroy.success'
    #     )
    #   else
    #     flash[:error] = requested_resource.errors.full_messages.join('<br/>')
    #   end
    #   redirect_to action: :index
    # end

    # def valid_action?(name, resource = resource_class)
    #   %w[edit destroy new].exclude?(name.to_s) && super
    # end

    # Override this method to specify custom lookup behavior.
    # This will be used to set the resource for the `show`, `edit`, and `update`
    # actions.
    #
    # def find_resource(param)
    #   Foo.find_by!(slug: param)
    # end
    def scoped_resource
      super.order(created_at: :desc)
    end
    # The result of this lookup will be available as `requested_resource`

    # Override this if you have certain roles that require a subset
    # this will be used to set the records shown on the `index` action.
    #
    # def scoped_resource
    #   super.includes([
    #                    :session,
    #                    { session: { program: :string_translations } }
    #                  ]).order(created_at: :desc)
    # end

    # Override `resource_params` if you want to transform the submitted
    # data before it's persisted. For example, the following would turn all
    # empty values into nil values. It uses other APIs such as `resource_class`
    # and `dashboard`:
    #
    # def resource_params
    #   params.require(resource_class.model_name.param_key).
    #     permit(dashboard.permitted_attributes).
    #     transform_values { |value| value == "" ? nil : value }
    # end

    # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
    # for more information
  end
end
