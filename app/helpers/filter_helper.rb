module FilterHelper
  def filters_config
    {
      funding: current_tenant.active_fundings_filter && Product.i18n.publication_status_published.where.not(funding: nil).present?,
      checkout_type: current_tenant.active_checkout_types_filter,
      skill: skills.present? && current_tenant.active_skills_filter,
      language: languages.count.positive? && current_tenant.active_languages_filter
    }
  end

  def should_display_filter_menu?(filter_param)
    params["#{filter_param}_ids"].present?
  end

  def filter_checked?(filter, filter_ids)
    return false unless filter_ids.present?

    return filter_ids.include?(filter.slug) if filter.respond_to?(:slug)

    return filter_ids.include?(filter.id.to_s) if filter.respond_to?(:id)

    filter_ids.include?(filter)
  end

  def filters_present?
    (current_tenant.active_skills_filter && skills.present?) ||
      (current_tenant.active_languages_filter && languages.count > 1)
  end
end
