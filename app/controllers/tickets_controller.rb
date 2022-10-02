class TicketsController < ApplicationController
  include DatalayerSupport
  skip_before_action :authenticate_user!, only: %i[create]
  helper_method :product

  def create
    if ticket.save
      TicketMailer.with(ticket: ticket).summary.deliver
      flash[:success] = I18n.t('callback_form_submission.success')
    else
      flash[:error] = ticket.errors.full_messages.join('</br>')
    end
    redirect_back(fallback_location: root_path)
  end

  def create_cpf_request
    TicketMailer.with(ticket: cpf_request).summary.deliver if cpf_request.save

    render layout: false
  end

  private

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

  def product
    @product = Product.find(params[:product_id])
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
