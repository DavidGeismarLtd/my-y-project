module Devise
  class CustomMailer < Mailer
    layout 'mailer'
    helper MailerHelper

    def subject_for(key)
      return super unless %w[invitation_instructions confirmation_instructions].include?(key.to_s)

      case key.to_s
      when 'invitation_instructions'
        if resource.is_a?(Administrator)
          I18n.t(
            'devise.mailer.invitation_instructions.administrator.subject',
            account_name: resource.account.name.capitalize
          )
        else
          I18n.t(
            'devise.mailer.invitation_instructions.user.subject',
            account_name: resource.account.name.capitalize
          )
        end
      when 'confirmation_instructions'
        I18n.t(
          'devise.mailer.confirmation_instructions.subject',
          account_name: resource.account.name.capitalize
        )
      end
    end
  end
end
