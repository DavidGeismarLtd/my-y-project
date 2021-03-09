class ContactFormSubmissionsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[new create]

  before_action :set_contact_form_submission, only: [:new]

  def new
    @editables = EditableFieldsCollection.new({
                                                value: Page.find_by_name('contact').editable_fields
                                              })
  end

  def create
    @contact_form_submission = ContactFormSubmission.new(contact_form_submission_params)
    if @contact_form_submission.valid?
      # TODO, send lead data to CRM
      ContactFormSubmissionService.perform(@contact_form_submission)
      flash[:success] = 'Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement'
      redirect_to '/contact' and return
    else
      render :new
    end
  rescue StandardError => e
    flash[:error] = "Votre message n'a pas pu être envoyé. Erreur: #{e.message}"

    redirect_back fallback_location: contact_path
  end

  private

  def contact_form_submission_params
    params.require(:contact_form_submission)
          .permit(
            :company_name,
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
