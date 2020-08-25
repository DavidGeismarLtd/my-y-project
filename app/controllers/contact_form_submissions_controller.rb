class ContactFormSubmissionsController < ApplicationController
  before_action :set_contact_form_submission, only: [:new]

  def new
    @editable_fields = EditableFieldsCollection.new({
      value: Page.find_by_name('contact').editable_fields
    })
  end

  def create
    if ContactFormSubmission.create!(contact_form_submission_params)
      # TODO, send lead data to CRM
      # TODO, send a email to Zedental
      # TODO, send a email to the user
      flash[:success] = 'Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement'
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
