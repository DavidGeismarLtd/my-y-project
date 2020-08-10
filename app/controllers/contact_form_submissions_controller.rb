class ContactFormSubmissionsController < ApplicationController
  before_action :set_contact_form_submission, only: [:new]

  def new; end

  def create
    if ContactFormSubmission.create!(contact_form_submission_params)
      # TODO, send lead data to CRM
      flash[:success] = 'Votre message a bien été soumis!'
      redirect_to '/contact' and return
    else
      render :new
    end
  end

  private

  def contact_form_submission_params
    params.require(:contact_form_submission)
          .permit(
            :first_name,
            :last_name,
            :email,
            :message
          )
  end

  def set_contact_form_submission
    @contact_form_submission = ContactFormSubmission.new
  end
end
