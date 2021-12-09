module FilterHelper
  def filter_active_klass(filter, filter_ids)
    return '' unless filter_ids.present?

    filter_ids.include?(filter.slug) ? 'active' : ''
  end

  def filters_present?
    @skills.present? || @languages.count > 1
  end
end
