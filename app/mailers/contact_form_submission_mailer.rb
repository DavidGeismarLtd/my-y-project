class ContactFormSubmissionMailer < ApplicationMailer
  RECEIVER_EMAIL = 'contact@zedental.com'
  default from: RECEIVER_EMAIL

  def confirm(submission)
    @submission = submission
    logger.info 'sending confirm email...'
    mail(
      to: submission.email,
      subject: 'Votre message à bien été envoyé à ZeDental'
    )
  end

  def notify(submission)
    @submission = submission
    logger.info 'sending notify email...'
    mail(
      to: RECEIVER_EMAIL,
      subject: "Nouveau message de contact de #{submission.first_name} #{submission.last_name}"
    )
  end
end
