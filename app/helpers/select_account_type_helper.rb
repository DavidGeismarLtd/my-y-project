module SelectAccountTypeHelper
  def account_types_options
    [
      [
        'individual_account',
        new_user_registration_path
      ],
      [
        'team_account',
        new_organization_path
      ],
      [
        'already_have_account',
        new_session_path(resource_name)
      ]
    ]
  end
end
