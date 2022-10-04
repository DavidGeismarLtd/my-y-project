module FilterHelper
  def filters_config
    {
      funding: current_tenant.active_fundings_filter && Product.i18n.publication_status_published.where.not(funding: nil).present?,
      checkout_type: current_tenant.active_checkout_types_filter,
      skill: skills.present? && current_tenant.active_skills_filter,
      language: languages.count.positive? && current_tenant.active_languages_filter
    }
  end

  def filter_active_klass(filter, filter_ids)
    return '' unless filter_ids.present?

    if filter.respond_to?(:slug)
      return filter_ids.include?(filter.slug) ? 'active' : ''
    end

    if filter.respond_to?(:id)
      return filter_ids.include?(filter.id.to_s) ? 'active' : ''
    end

    filter_ids.include?(filter) ? 'active' : ''
  end

  def filters_present?
    (current_tenant.active_skills_filter && skills.present?) ||
      (current_tenant.active_languages_filter && languages.count > 1)
  end
end
