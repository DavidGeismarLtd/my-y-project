module FilterHelper
  def filters_config
    {
      funding: current_tenant.active_fundings_filter && Product.where('publication_status ->> ? = ?', I18n.locale,
                                                                      'true').where.not(funding: nil).present?,
      acquisition_mode: current_tenant.active_checkout_types_filter,
      skill: skills.present? && current_tenant.active_skills_filter,
      language: languages.count.positive? && current_tenant.active_languages_filter,
      category: categories.present?
    }
  end

  def should_display_filters?
    params[:acquisition_mode_ids] ||
      params[:skill_ids] ||
      params[:categrory_ids] ||
      params[:language_ids]
  end

  def should_display_filter_submenu?(filter_param)
    params["#{filter_param}_ids"].present?
  end

  def filter_checked?(filter, filter_ids)
    return false unless filter_ids.present?

    return filter_ids.include?(filter.slug) if filter.respond_to?(:slug)

    return filter_ids.include?(filter.id.to_s) if filter.respond_to?(:id)

    filter_ids.include?(filter)
  end

  def should_render_filters_on_homepage?
    @should_render_filter ||= should_render_filter? && current_tenant.global_config.show_filters_on_homepage
  end

  def should_render_filter?
    @should_render_filter ||= filters_present? || params[:display_filters]
  end

  def filters_present?
    (current_tenant.active_skills_filter && skills.present?) ||
      (current_tenant.active_languages_filter && languages.count > 1)
  end
end
