# app/controllers/demo_accounts_controller.rb
class DemoAccountsController < ActionController::Base
  protect_from_forgery with: :null_session

  # before_action :authenticate

  # def create
  #   if too_many_accounts?
  #     render json: { error: 'Too many demo accounts created. Please try again later.' }, status: :too_many_requests
  #   elsif valid_payload?
  #     answers = extract_answers_from_payload
  #     answers.merge!(default_currency_code: 'EUR', enterprise_features: true, with_stripe_account: true,
  #                    with_lms_sync: true, openai: with_openai?(answers))
  #     account = DemoAccountCreationJob.perform_later(answers)
  #     render json: { message: 'Demo account created successfully', account: }, status: :created
  #   else
  #     render json: { error: 'Invalid payload' }, status: :unprocessable_entity
  #   end
  # end

  private

  def too_many_accounts?
    # Assuming you have a created_at column in your DemoAccount model
    recent_accounts_count = Account.where('created_at > ?', 20.hours.ago).count
    recent_accounts_count > 20
  end

  def with_openai?(answers)
    (answers[:context].present? && answers[:industry].present?) || answers[:with_clearbit_company_domain].present?
  end

  def authenticate
    provided_signature = request.headers['X-Typeform-Signature']
    return if valid_signature?(provided_signature)

    render json: { error: 'Unauthorized' }, status: :unauthorized
  end

  def valid_signature?(provided_signature)
    computed_signature = compute_hmac_signature(request.raw_post)
    ActiveSupport::SecurityUtils.secure_compare(computed_signature, provided_signature)
  end

  def compute_hmac_signature(data)
    OpenSSL::HMAC.hexdigest('SHA256', Rails.application.config.typeform_secret, data)
  end

  def valid_payload?
    params[:event_type] == 'form_response' && params[:form_response].present?
  end

  def lms_type(lms_label)
    case lms_label
    when 'Moodle'
      'moodle'
    when 'Rise Up', 'Riseup'
      'rise_up'
    when '360Learning'
      'three_sixty_learning'
    end
  end

  def get_locale(language_label)
    case language_label
    when 'Anglais'
      'en'
    when 'Français'
      'fr'
    end
  end

  def extract_answers_from_payload
    answers_hash = {}
    params[:form_response][:answers].each do |answer|
      case answer[:type]
      when 'email'
        answers_hash[:account_owner_email] = answer[:email]
      when 'choice'
        if answer[:field][:ref] == 'lms_name'
          answers_hash[:lms_type] = lms_type(answer[:choice][:label])
        elsif answer[:field][:ref] == 'language'
          answers_hash[:default_language_code] = get_locale(answer[:choice][:label])
        elsif answer[:field][:ref] == 'industry'
          answers_hash[:industry] = answer[:choice][:label]
        end
      when 'text'
        if answer[:field][:ref] == 'subdomain'
          original_subdomain = answer[:text].parameterize
          answers_hash[:subdomain] = ensure_unique_subdomain(original_subdomain)
        elsif answer[:field][:ref] == 'website_domain'
          answers_hash[:with_clearbit_company_domain] = answer[:text]
        elsif answer[:field][:ref] == 'context'
          answers_hash[:context] = answer[:text]
        end
      when 'file_url'
        answers_hash[:logo_url] = answer[:file_url] if answer[:field][:ref] == 'logo_url'
      end
    end
    # log answers_hash
    #
    puts '------------------------------------------------'
    Rails.logger.info answers_hash.inspect
    puts '------------------------------------------------'
    answers_hash
  end

  def ensure_unique_subdomain(original_subdomain)
    # Use the original subdomain if it's available
    return original_subdomain unless Account.exists?(subdomain: original_subdomain)

    # Otherwise, keep trying a new subdomain with a unique ID appended until an available one is found
    unique_subdomain = original_subdomain
    unique_subdomain = "#{original_subdomain}-#{SecureRandom.hex(4)}" while Account.exists?(subdomain: unique_subdomain)

    unique_subdomain
  end
end
