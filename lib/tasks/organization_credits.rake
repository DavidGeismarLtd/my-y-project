# frozen_string_literal: true

# TODO: add logs
namespace :organization_credits do
  desc 'create organization owner'
  task expire_credits: :environment do
    # find all organization credits that are used
    # and have an absolute expiration date that is passed
    # and set their status to expired
    used_credits_to_expire = OrganizationCredit.where(status: 'used').where('absolute_expiration_date <= ?', Time.zone.now).joins(:registration)
    used_credits_to_expire.each do |organization_credit|
      if organization_credit.registration
        ActiveRecord::Base.transaction do
          organization_credit.registration.revoke_access!(rationale: 'credit_expiration')
          organization_credit.expire!
        end
      else
        Sentry.capture_message("OrganizationCredit #{organization_credit.id} has no registration but is used and has an absolute expiration date that is passed.")
      end
    end
  end
end
