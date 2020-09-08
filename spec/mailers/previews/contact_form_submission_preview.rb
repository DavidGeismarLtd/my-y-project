# Preview all emails at http://localhost:3000/rails/mailers/contact_form_submission
class ContactFormSubmissionPreview < ActionMailer::Preview

  # Preview this email at http://localhost:3000/rails/mailers/contact_form_submission/confirm
  def confirm
    ContactFormSubmissionMailer.confirm(ContactFormSubmission.last)
  end

  def send
    ContactFormSubmissionMailer.notify(ContactFormSubmission.last)
  end
end
