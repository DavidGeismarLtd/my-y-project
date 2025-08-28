class TicketsController < ApplicationController
  include DatalayerSupport
  skip_before_action :authenticate_user!, only: %i[create create_cpf_request]

  def create
  # Build the record first so errors can attach cleanly if recaptcha fails
    t = ticket

    unless verify_recaptcha(model: t, response: params['g-recaptcha-response'], remote_ip: request.remote_ip)
      # capture details
      details = (respond_to?(:recaptcha_reply) && recaptcha_reply) || {}
      Rails.logger.warn("[reCAPTCHA] failed: #{details.inspect}")

      flash[:error] = t.errors.full_messages.presence ||
                      "reCAPTCHA verification failed (#{details['error-codes'] || 'unknown'}). Please try again."
      return redirect_back(fallback_location: root_path)
    end

    if t.save
      notify_tenant!(t)
      flash[:success] = I18n.t('callback_form_submission.success')
    else
      flash[:error] = t.errors.full_messages.join('</br>')
    end
    redirect_back(fallback_location: root_path)
  end

  def create_cpf_request
    @product = Product.find(cpf_request.product_id)
    notify_tenant!(cpf_request) if cpf_request.save

    # render layout: false
  end

  private

  def notify_tenant!(request)
    AccountNotificationsMailer.with(ticket: request).new_ticket.deliver_later
  end

  def cpf_request
    @cpf_request ||= if current_user&.customer?
                       current_user.tickets.new(cpf_request_params)
                     else
                       Ticket.new(cpf_request_params)
                     end
  end

  def ticket
    @ticket ||= if current_user&.customer?
                  current_user.tickets.new(ticket_params)
                else
                  Ticket.new(ticket_params)
                end
  end

  def cpf_request_params
    params.require(:ticket)
          .permit(
            :first_name,
            :last_name,
            :email,
            :phone_number,
            :product_id,
            :contact_kind,
            :contact_level,
            :kind
          )
  end

  def ticket_params
    params.require(:ticket)
          .permit(
            :first_name,
            :last_name,
            :email,
            :message,
            :company_name,
            :learners_count,
            :phone_number,
            :product_id,
            :contact_kind,
            :contact_level,
            :kind
          )
  end
end
