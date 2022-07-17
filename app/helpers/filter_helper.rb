module FilterHelper
  def filter_active_klass(filter, filter_ids)
    return '' unless filter_ids.present?

    if filter.respond_to?(:slug)
      filter_ids.include?(filter.slug) ? 'active' : ''
    else
      filter_ids.include?(filter) ? 'active' : ''
    end
  end

  def filters_present?
    (current_tenant.active_skills_filter && skills.present?) ||
      (current_tenant.active_languages_filter && languages.count > 1)
  end
end
