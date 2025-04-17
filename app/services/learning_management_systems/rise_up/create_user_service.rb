module LearningManagementSystems
  module RiseUp
    class CreateUserService < ApplicationService
      attr_accessor :user, :account, :user_activation_date

      MAX_RETRIES = 3

      SUPPORTED_LANGUAGES = {
        'en' => 'english',
        'fr' => 'french',
        'es' => 'spanish',
        'de' => 'german',
        'it' => 'italian',
        'pt' => 'portuguese',
        'nl' => 'dutch',
        'ru' => 'russian',
        'zh' => 'chinese',
        'ja' => 'japanese',
        'ar' => 'arabic',
        'th' => 'thai',
        'pl' => 'polish',
        'bg' => 'bulgarian',
        'cs' => 'czech',
        'el' => 'greek',
        'ko' => 'korean',
        'tr' => 'turkish',
        'vi' => 'vietnamese',
        'sr' => 'serbian',
        'br' => 'brazilian',
        'uk' => 'ukrainian'
      }

      def initialize(user:, user_activation_date: nil)
        self.account = user.account
        self.user = user
        self.user_activation_date = user_activation_date
        super()
      end

      # Les mots de passe doivent comporter au moins 1 chiffre(s).
      # Les mots de passe doivent comporter au moins 1 lettre(s) majuscule(s).
      # Les mots de passe doivent comporter au moins 1 caractère(s) spéciaux tels que *, - ou #.
      # check if we should store moodle password in an encrypted way
      def call
        lms_user = rise_up_user
        user.update(
          lms_data: lms_user,
          lms_id: lms_user.id,
          lms_email: user.email,
          lms_creation_status: 'user_created'
        )
      end

      def rise_up_user
        retry_count = 0
        begin
          @rise_up_user = account.lms_client.create_user(
            rise_up_user_params(retry_count)
          )
        rescue ::RiseUp::ApiResponseError => e
          raise e unless e.message.include?('invalid_request - Username already exists')

          retry_count += 1
          raise e if retry_count >= MAX_RETRIES

          retry
        end
      end

      def rise_up_user_params(retry_count = 0)
        base_params = rise_up_user_base_params(retry_count)
        if account.global_config.rise_up_partner_id.present?
          base_params.merge!({ idpartner: account.global_config.rise_up_partner_id, type: 'external' })
        end

        if user_activation_date.present?
          base_params.merge!(activated_date_params)
        end

        base_params
      end

      # 

      def rise_up_user_base_params(retry_count = 0)
        # with indifferent access supported language

        language = SUPPORTED_LANGUAGES[account.default_language_code] || 'french'

        {
          email: user.email,
          username: username(retry_count),
          firstname: user.first_name,
          lastname: user.last_name,
          language:,
          sendemail: true,
          # timezone: account.human_timezone,
          role: 'user',
          sso: true
        }
      end

      def activated_date_params
       { activateddate: user_activation_date.strftime('%Y-%m-%d %H:%M:%S') }
      end

      def username(retry_count)
        if retry_count.zero?
          user.email
        else
          user.email + "_#{retry_count}"
        end
      end
    end
  end
end
