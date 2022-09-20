class TicketsController < ApplicationController
  include DatalayerSupport
  skip_before_action :authenticate_user!, only: %i[create]

  def create
    if ticket.save
      TicketMailer.with(ticket: ticket).summary.deliver
      flash[:success] = I18n.t('callback_form_submission.success')
    else
      flash[:error] = ticket.errors.full_messages.join('</br>')
    end
    redirect_back(fallback_location: root_path)
  end

  private

  def ticket
    @ticket ||= if current_user&.customer?
                  current_user.tickets.new(ticket_params)
                else
                  Ticket.new(ticket_params)
                end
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
            :program_id,
            :contact_kind,
            :contact_level,
            :kind
          )
  end
end
