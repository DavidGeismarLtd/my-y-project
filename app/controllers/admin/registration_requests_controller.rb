module Admin
  class RegistrationRequestsController < Admin::ApplicationController
    include StripeSupport
    include AdministrateExportable::Exporter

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
      requested_resource.deliver_access_or_seats

      RegistrationRequestMailer.with(registration_request: requested_resource).request_approved.deliver_later
      flash[:notice] = I18n.t('admin.registration_requests.registration_request_approved')
      redirect_to admin_registration_requests_path(requested_resource)
    end

    def approve_subject_to_payment
      begin
        ::RegistrationRequests::ApproveSubjectToPaymentService.call(requested_resource)
        RegistrationRequestMailer.with(registration_request: requested_resource).request_approved_subject_to_payment.deliver_later
        flash[:notice] = I18n.t('admin.registration_requests.payment_link_sent')
      rescue MissingStripePriceId => e
        flash[:error] = I18n.t('admin.registration_requests.missing_stripe_price_id')
      rescue InconsistentStripePaymentModeError => e
        flash[:error] = I18n.t('admin.registration_requests.inconsistent_stripe_payment_mode')
      rescue  Stripe::InvalidRequestError => e
        flash[:error] = e.message
      ensure
        redirect_to admin_registration_requests_path(requested_resource)
      end
    end

    def reject
      requested_resource.update!(status: 'rejected', rejection_reason: params[:registration_request][:rejection_reason])
      RegistrationRequestMailer.with(registration_request: requested_resource).request_rejected.deliver_later
      flash[:notice] = I18n.t('admin.registration_requests.registration_request_rejected')
      redirect_to admin_registration_requests_path
    end
  end
end
