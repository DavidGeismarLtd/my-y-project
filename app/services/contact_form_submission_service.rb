class ContactFormSubmissionService
  def initialize(submission)
    self.submission = submission
    @email = submission.email
  end

  def perform
    # TODO, check with zedental if they still want us to send those emails
    # They can be seen as transactionnal but I think they are marketing opportunities
    # once they are on Sellsy
    # for now I disable the sending

    # send_contact_form_submission_confirmation_email_to_sender
    # send_contact_form_submission_email_to_reciever
    ActiveRecord::Base.transaction do
      self.prospect = find_or_create_prospect
      create_opportunity
    end
  end

  class << self
    def perform(*args)
      new(*args).perform
    end
  end

  private

  attr_accessor :submission, :prospect

  def send_contact_form_submission_confirmation_email_to_sender
    ContactFormSubmissionMailer.confirm(submission).deliver_now
  end

  def send_contact_form_submission_email_to_reciever
    ContactFormSubmissionMailer.notify(submission).deliver_now
  end

  def find_or_create_prospect
    self.prospect = Prospect.find_by(third_email: submission.email)
    self.prospect = Prospect.create!(prospect_params) if prospect.blank?
  end

  def create_opportunity
    Opportunity.create!(
      opportunity_params
    )
  end

  def opportunity_name
    <<-NAME.squish
      Demande de contact: #{submission.company_name.upcase} #{submission.first_name} #{submission.last_name}
    NAME
  end

  def opportunity_brief
    <<-BRIEF
      DEMANDE DE CONTACT
      Pour le prospect #{submission.first_name} #{submission.last_name} #{submission.company_name}
      Message: #{submission.message}
    BRIEF
  end

  def prospect_params
    {
      third_name: submission.company_name,
      third_type: submission.company_name.present? ? 'company' : 'person',
      third_email: submission.email,
      contact_name: submission.last_name,
      contact_forename: submission.first_name,
      contact_email: submission.email
    }
  end

  def opportunity_params
    {
      linkedtype: 'prospect',
      linkedid: prospect.sellsy_prospect_id,
      sourceid: ENV.fetch('SELLSY_WEBSITE_SOURCE_ID'),
      name: opportunity_name,
      potential: 0,
      due_date: 48.hours.from_now.to_i,
      funnelid: ENV.fetch('SELLSY_CONTACT_FUNNEL_ID'),
      stepid: ENV.fetch('SELLSY_CONTACT_FUNNEL_INITIAL_STEP_ID'),
      proba: ENV.fetch('SELLSY_DEFAULT_PROBABILITY'),
      brief: opportunity_brief,
      staffs: ENV.fetch('SELLSY_STAFF_ID_DAVID_DJIAN'),
      contacts: prospect.sellsy_prospect_id.to_s,
      prospectable: prospect
    }
  end
end
