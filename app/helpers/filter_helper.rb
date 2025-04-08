module FilterHelper
  def filters_config
    {
      funding: current_tenant.active_fundings_filter && Product.published_in_locale.funded.present?,
      acquisition_mode: current_tenant.active_checkout_types_filter,
      skill: skills.present? && current_tenant.active_skills_filter,
      language: languages.present? && current_tenant.active_languages_filter,
      category: categories.present?,
      entity: current_tenant.entities.present? && current_tenant.active_entities_filter,
      duration: current_tenant.active_duration_filter,
    }
  end



  def should_display_filters?
    params[:acquisition_mode_ids] ||
      params[:skill_ids] ||
      params[:categrory_ids] ||
      params[:language_ids]
  end

  def should_display_filter_submenu?(filter_param)
    case filter_param.to_s
    when "duration"
      params[:duration_range].present?
    when "category"
      params[:category_ids].present?
    when "skill"
      params[:skill_ids].present?
    when "language"
      params[:language_ids].present?
    when "entity"
      params[:entity_ids].present?
    when "funding"
      params[:funding_ids].present?
    when "acquisition_mode"
      params[:acquisition_mode_ids].present?
    when "entity"
      params[:entity_ids].present?
    else
      false
    end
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
      (current_tenant.active_languages_filter && languages.count > 1) ||
      (current_tenant.active_entities_filter && current_tenant.entities.present?)
  end
end
