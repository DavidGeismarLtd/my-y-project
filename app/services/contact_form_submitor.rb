class ContactFormSubmitor
  def initialize submission
    @submission = submission
    @email = submission.email
  end

  def perform
    send_contact_form_submission_confirmation_email_to_sender
    send_contact_form_submission_email_to_reciever
  end

  class << self
    def perform *args
      new(*args).perform
    end
  end

  private

  def send_contact_form_submission_confirmation_email_to_sender
    ContactFormSubmissionMailer.confirm(@submission).deliver_now
  end

  def send_contact_form_submission_email_to_reciever
    ContactFormSubmissionMailer.notify(@submission).deliver_now
  end


  def check_requirements

  end
end
