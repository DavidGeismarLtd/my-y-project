module OrganizationHelper
  def organization_path_header
    return organizations_path if current_user.organizations.count > 1

    organization_path(current_user.organizations.first)
  end

  def popover_collaborator_list(session)
    collaborators = organization.collaborator_registrations_for(session)
    return unless collaborators.present?

    collaborators.map do |registration|
      "<li style='color: white'>#{registration.user.full_name} - #{registration.user.email}</li>"
    end.join(', ')
  end

  def credit_budget_info_on_product(organization, product)
    return nil if product.acquisition_mode_free?

    valid_credit_for_product_count = organization.valid_credits_for(product).count

    return valid_credit_for_product_count unless valid_credit_for_product_count.zero?
  end

  def available_seats_tag_organization_session(count)
    if count.zero?
      I18n.t('views.organizations.show.rows.no_seats_available')
    else
      I18n.t('views.organizations.show.rows.available_seats', count: count)
    end
  end
end
