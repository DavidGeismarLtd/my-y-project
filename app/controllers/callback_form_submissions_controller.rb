class CallbackFormSubmissionsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[create]

  def create
    cbfs = CallbackFormSubmission.new(callback_form_submission_params)
    if cbfs.valid?
      # simple create in database
      Ticket.create(
        callback_form_submission_params.merge(user_id: current_user&.id)
      )
      flash[:success] = 'Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement'
      redirect_back fallback_location: root_path and return
    else
      @program = Program.find(callback_form_submission_params[:program_id])
      render 'programs/show'
    end
  rescue StandardError => e
    flash[:error] = "Votre message n'a pas pu être envoyé."
    Sentry.capture_exception(e)

    redirect_back fallback_location: program_path(callback_form_submission_params[:program_id])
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
