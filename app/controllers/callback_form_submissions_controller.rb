class CallbackFormSubmissionsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[create]

  def create
    @callback_form_submission = CallbackFormSubmission.new(
      callback_form_submission_params
    )
    if @callback_form_submission.valid?
      # simple create in database
      ticket = Ticket.new(
        callback_form_submission_params.merge(
          user_id: current_user&.id
        )
      )
      if ticket.save
        TicketMailer.with(ticket: ticket).summary.deliver if current_tenant.email_recipient
        flash[:success] = I18n.t('callback_form_submission.success')
        redirect_to program_path(@callback_form_submission.program_id)
      end
    else
      flash[:error] = @callback_form_submission.errors.full_messages.join('</br>')
      @program = Program.find(@callback_form_submission.program_id)
      render 'programs/show'
    end
  end

  private

  def callback_form_submission_params
    params.require(:callback_form_submission)
          .permit(
            :first_name,
            :last_name,
            :email,
            :message,
            :phone_number,
            :program_id,
            :company_name,
            :required_expertise
          )
  end
end
