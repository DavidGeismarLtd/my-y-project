module OrganizationHelper
  def organization_path_header
    return organizations_path if current_user.organizations.count > 1

    organization_path(current_user.organizations.first)
  end

  def popover_collaborator_list(session)
    collaborators = organization.collaborator_registrations_for(session)
    if collaborators.present?
      collaborators.map do |registration|
        "<li style='color: white'>#{registration.user.full_name} - #{registration.user.email}</li>"
      end.join(', ')
    end
  end

  def row_button_type(organization, product)
    # si credit/or budget -> enroll_button
    # else buy_credits button
    if organization.can_spend_on_product(product)
      return 'enroll_button' unless product.program

      return 'enroll_button' if product.program.sessions_with_future_end_date.available_seats

      'coming_soon'
    elsif organization.management_mode_buy?
      'buy_credit'
    end
  end

  def credit_budget_info_on_product(organization, product)
    return nil if product.stripe_checkout_mode_free?

    valid_credit_for_product_count = organization.valid_credits_for(product).count

    return valid_credit_for_product_count unless valid_credit_for_product_count.zero?
  end
end
