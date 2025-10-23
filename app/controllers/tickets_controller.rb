class TicketsController < ApplicationController
  include DatalayerSupport
  skip_before_action :authenticate_user!, only: %i[create create_cpf_request]

  def create

    # Honeypot check — block bots silently
    if params.dig(:ticket, :nickname).present?
      Rails.logger.warn "[SPAM] Honeypot triggered from IP: #{request.remote_ip} | Params: #{params.inspect}"
      head :forbidden and return
    end

    @ticket = ticket # build ticket with params

    unless verify_recaptcha(model: @ticket)
      flash.now[:error] = @ticket.errors.full_messages.presence || ["reCAPTCHA verification failed. Please try again."]
      return render_contact_form
    end

    if @ticket.save
      notify_tenant!(@ticket)
      flash[:success] = I18n.t('callback_form_submission.success')
      if @ticket.product_id.present?
        product = Product.find_by(id: @ticket.product_id)
        if product
          return redirect_to product_path(I18n.locale, product)
        end
      end
      redirect_back(fallback_location: root_path)
    else
      Rails.logger.error "Ticket failed to save: #{@ticket.errors.full_messages}"
      flash.now[:error] = @ticket.errors.full_messages.join('</br>')
      render_contact_form
    end
  end

  def create_cpf_request
    @product = Product.find(cpf_request.product_id)
    notify_tenant!(cpf_request) if cpf_request.save

    # render layout: false
  end

  private


  # This helper decides which view to re-render based on context
  def render_contact_form
    if params[:ticket][:product_id].present?
      @product = Product.find(params[:ticket][:product_id])
      render 'products/show', locals: { product: @product, ticket: @ticket }
    else
      # Re-render contact page (supply the locals the view expects)
      @page = Page.find_by(name: 'contact')
      @editables = EditableFieldsCollection.new(value: @page.editable_fields)

      render 'static_pages/contact', locals: { page: @page, editables: @editables, ticket: @ticket }
    end
  end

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
