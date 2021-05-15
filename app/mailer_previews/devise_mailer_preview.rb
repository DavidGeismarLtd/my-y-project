class DeviseMailerPreview < ActionMailer::Preview
  def confirmation_instructions_user
    Devise::Mailer.confirmation_instructions(User.first, {})
  end

  def confirmation_instructions_administrator
    Devise::Mailer.confirmation_instructions(Administrator.first, {})
  end

  def unlock_instructions
    Devise::Mailer.unlock_instructions(User.first, 'faketoken')
  end

  def reset_password_instructions
    Devise::Mailer.reset_password_instructions(User.first, 'faketoken')
  end

  def invitation_instructions
    Devise::Mailer.invitation_instructions(User.first, {})
  end
end
