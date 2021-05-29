class DeviseMailerPreview < ActionMailer::Preview
  def confirmation_instructions_user
    Devise::CustomMailer.confirmation_instructions(User.first, {})
  end

  def unlock_instructions
    Devise::CustomMailer.unlock_instructions(User.first, 'faketoken')
  end

  def reset_password_instructions
    Devise::CustomMailer.reset_password_instructions(User.first, 'faketoken')
  end

  def invitation_instructions_user
    Devise::CustomMailer.invitation_instructions(User.first, {})
  end

  def invitation_instructions_admin
    Devise::CustomMailer.invitation_instructions(
      Administrator.new(
        email: 'admintest@gmail.com',
        account_id: Account.first.id
      ),
      {}
    )
  end
end
