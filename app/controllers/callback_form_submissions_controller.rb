class CallbackFormSubmissionsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[create]

  def create
    @callback_form_submission = CallbackFormSubmission.new(callback_form_submission_params)
    if @callback_form_submission.valid?
      # simple create in database
      Ticket.create!(
        callback_form_submission_params.merge(user_id: current_user&.id)
      )
      flash[:success] = 'Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement'
      redirect_to program_path(@callback_form_submission.program_id)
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
