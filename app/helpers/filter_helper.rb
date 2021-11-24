module FilterHelper
  def filter_active_klass(filter, filter_ids)
    return '' unless filter_ids.present?

    filter_ids.include?(filter.id.to_s) ? 'active' : ''
  end
end
