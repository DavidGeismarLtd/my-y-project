class CallbackFormSubmissionService
  CALLBACK_FUNNELS_IDS = {
    'teaching' => ENV.fetch('SELLSY_TEACHING_CALLBACK_FUNNEL_ID'),
    'administrative' => ENV.fetch('SELLSY_ADMINISTRATIVE_CALLBACK_FUNNEL_ID')
  }.freeze

  CALLBACK_FUNNELS_INITIAL_STEPS_IDS = {
    'teaching' => ENV.fetch('SELLSY_TEACHING_CALLBACK_FUNNEL_INITIAL_STEP_ID'),
    'administrative' => ENV.fetch('SELLSY_ADMINISTRATIVE_CALLBACK_FUNNEL_INITIAL_STEP_ID')
  }.freeze

  def initialize(submission)
    self.submission = submission
  end

  def perform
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

  def find_or_create_prospect
    prospect = Prospect.find_by(third_email: submission.email)
    return prospect if prospect.present?

    Prospect.create_with_sellsy(prospect_params)
  end

  def create_opportunity
    Opportunity.create_with_sellsy(
      opportunity_params
    )
  end

  def opportunity_name
    <<-NAME.squish
      Demande de rappel: #{submission.company_name.upcase} #{submission.first_name} #{submission.last_name}
      pour la formation #{Program.find(submission.program_id).title}
    NAME
  end

  def opportunity_brief
    <<-BRIEF
      DEMANDE DE RAPPEL
      Pour le prospect #{submission.first_name} #{submission.last_name} #{submission.company_name}
      Pour en savoir plus sur la formation: #{Program.find(submission.program_id).title}
      Message: #{submission.message}
    BRIEF
  end

  def prospect_params
    {
      third_name: submission.company_name,
      third_type: submission.company_name.present? ? 'corporation' : 'person',
      third_email: submission.email,
      contact_name: submission.last_name,
      contact_forename: submission.first_name,
      contact_email: submission.email,
      contact_mobile: submission.phone_number
    }
  end

  def opportunity_params
    {
      linkedtype: 'prospect',
      linkedid: prospect.sellsy_prospect_id,
      sourceid: ENV.fetch('SELLSY_WEBSITE_SOURCE_ID'),
      name: opportunity_name,
      potential: Program.find(submission.program_id).price_in_euros,
      due_date: 48.hours.from_now.to_i,
      funnelid: CALLBACK_FUNNELS_IDS[submission.required_expertise] || ENV.fetch('SELLSY_CALLBACK_FUNNEL_ID'),
      stepid: CALLBACK_FUNNELS_INITIAL_STEPS_IDS[submission.required_expertise] || ENV.fetch('SELLSY_CALLBACK_FUNNEL_INITIAL_STEP_ID'),
      proba: ENV.fetch('SELLSY_DEFAULT_PROBABILITY'),
      brief: opportunity_brief,
      staffs: ENV.fetch('SELLSY_STAFF_ID_DAVID_DJIAN'),
      contacts: prospect.sellsy_prospect_id.to_s,
      prospectable: prospect
    }
  end
end
