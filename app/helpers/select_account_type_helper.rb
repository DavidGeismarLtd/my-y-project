module SelectAccountTypeHelper
  def account_types_options
    [
      [
        'individual_account',
        new_user_registration_path(
          checkout_type: params[:checkout_type],
          checkout: params[:checkout]&.to_unsafe_h
        )
      ],
      [
        'team_account',
        new_organization_path(
          checkout_type: params[:checkout_type],
          checkout: params[:checkout]&.to_unsafe_h
        )
      ],
      [
        'already_have_account',
        new_session_path(
          resource_name,
          checkout_type: params[:checkout_type],
          checkout: params[:checkout]&.to_unsafe_h
        )
      ]
    ]
  end
end
