class ManagerValidator < ActiveModel::Validator
  MAX_PER_ACCOUNT = 4
  MAX_PER_ACCOUNT_TEST = 10
  def validate(record)
    if Manager.count > max_admins_per_account
      record.errors.add(
        :max_num_admins,
        I18n.t(
          'activerecord.errors.models.administrator.max_reached'
        )
      )
    end

    if record.account.email_recipient
      record.errors.add(
        :max_email_recipients,
        I18n.t(
          'activerecord.errors.models.administrator.already_email_recipient'
        )
      )
    end
  end

  private

  def max_admins_per_account
    return MAX_PER_ACCOUNT_TEST if ApplicationController.helpers.current_tenant_and_lms_test_account?

    MAX_PER_ACCOUNT
  end
end
