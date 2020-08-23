class CallbackFormSubmissionsController < ApplicationController

  def create
    if CallbackFormSubmission.create!(callback_form_submission_params)
      # TODO, send lead data to CRM
      # TODO, send a email to Zedental
      # TODO, send a email to the user
      flash[:success] = 'Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement'
      redirect_back fallback_location: root_path and return
    else
      flash[:error] = 'Votre message n\'a pas pu être envoyé'

      redirect_back fallback_location: root_path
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
            :training_id
          )
  end
end
