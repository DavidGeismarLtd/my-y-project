module FilterHelper
  def filter_active_klass(filter, filter_ids)
    return '' unless filter_ids.present?

    filter_ids.include?(filter.slug) ? 'active' : ''
  end
end
