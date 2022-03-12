class TicketsController < ApplicationController
  include DatalayerSupport
  after_action :set_datalayer, only: :create
  skip_before_action :authenticate_user!, only: %i[create]

  def create
    @ticket = current_user&.customer? ? current_user.tickets.new(ticket_params) : Ticket.new(ticket_params)
    if @ticket.save
      TicketMailer.with(ticket: @ticket).summary.deliver
      flash[:success] = I18n.t('callback_form_submission.success')
    else
      flash[:error] = @ticket.errors.full_messages.join('</br>')
    end
    redirect_to_back(callback_form_submission: 'success')
  end

  private

  def datalayer_params
    {
      event: 'form_submitted'
    }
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
            :program_id
          )
  end
end
