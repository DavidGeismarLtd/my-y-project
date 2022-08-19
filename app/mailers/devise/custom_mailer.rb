module Devise
  class CustomMailer < Mailer
    layout 'mailer'
    helper MailerHelper

    def subject_for(key)
      return super unless %w[invitation_instructions confirmation_instructions].include?(key.to_s)

      case key.to_s
      when 'invitation_instructions'
        subject_for_invitation_instructions
      when 'confirmation_instructions'
        I18n.t(
          'devise.mailer.confirmation_instructions.subject',
          account_name: resource.account.human_name
        )
      end
    end

    def subject_for_invitation_instructions
      user_type = if resource.account_owner?
                    'account_owner'
                  elsif resource.manager?
                    'administrator'
                  elsif resource.organization_owner?
                    'organization_owner'
                  else
                    'user'
                  end
      I18n.t(
        "devise.mailer.invitation_instructions.#{user_type}.subject",
        account_name: resource.account.human_name
      )
    end
  end
end
