module Admin
  class RegistrationRequestsController < Admin::ApplicationController
    include StripeSupport
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.
    #
    # def update
    #   super
    #   send_foo_updated_email(requested_resource)
    # end

    # Override this method to specify custom lookup behavior.
    # This will be used to set the resource for the `show`, `edit`, and `update`
    # actions.
    #
    # def find_resource(param)
    #   Foo.find_by!(slug: param)
    # end

    def approve
      # 1 create payment link for the line_items of the registration_request
      # 2 send email to the user with the payment link
      # 3 update the registration_request status to waiting_for_payment
      # 4 redirect to the registration_request index
      requested_resource.update(status: 'approved')
      requested_resource.create_registrations_and_unlock_access

      RegistrationRequestMailer.with(registration_request: requested_resource).request_approved.deliver_later
      flash[:notice] = I18n.t('admin.registration_requests.registration_request_approved')
      redirect_to admin_registration_requests_path(requested_resource)
    end

    def approve_subject_to_payment
      payment_link = Stripe::PaymentLink.create(
        payment_link_params,
        stripe_headers(account: current_tenant)
      )
      requested_resource.update!(stripe_payment_link_data: payment_link, status: 'approved_subject_to_payment')
      RegistrationRequestMailer.with(registration_request: requested_resource).request_approved_subject_to_payment.deliver_later
      flash[:notice] = I18n.t('admin.registration_requests.payment_link_sent')
      redirect_to admin_registration_requests_path(requested_resource)
    end

    def reject
      RegistrationRequestMailer.with(registration_request: requested_resource).request_rejected.deliver_later
      requested_resource.update!(status: 'rejected')
      flash[:notice] = I18n.t('admin.registration_requests.registration_request_rejected')
      redirect_to admin_registration_requests_path
    end


    private

    def payment_link_params
      { 
        line_items: requested_resource.build_stripe_line_items,
        automatic_tax: {  enabled: current_tenant.global_config.stripe_tax },
        billing_address_collection: 'auto',
        restrictions: {
          # just change this to 1 after
          completed_sessions: {
            limit: 10
        }
        },
        allow_promotion_codes: true,
        after_completion: {
          type: 'redirect',
          redirect: {
            url: "#{thank_you_url(locale: I18n.locale, host: current_tenant.app_host, registration_request_id: requested_resource.id)}?checkout_session_id={CHECKOUT_SESSION_ID}"
          }
        },
        metadata: base_stripe_metadata
      }
    end

    def base_stripe_metadata
      {
        user_id: requested_resource.user_id,
        registration_request_id: requested_resource.id,
        products: requested_resource.products_metadata.to_json,
        account_id: current_tenant.id
      }
    end

    def build_line_items
      requested_resource.build_stripe_line_items
    end
  end
end
