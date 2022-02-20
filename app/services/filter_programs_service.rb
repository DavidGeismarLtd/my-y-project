class FilterProgramsService
  def initialize(params)
    @params = params
  end

  def perform
    filtered_programs = visible_programs

    filtered_programs = filtered_programs.where.not(id: unavailable_program_ids_for_current_locale)

    if @params[:skill_ids].present?
      skill_ids = Skill.where(slug: @params[:skill_ids]).pluck(:id)
      filtered_programs = filtered_programs.joins(:visible_programs_skills).where('skill_id IN (?)', skill_ids)
    end

    if @params[:language_id]
      language_id = Language.friendly.find(@params[:language_id]).id
      filtered_programs = filtered_programs.joins(:languages_programs).where('languages_programs.language_id': language_id)
    end

    if @params[:skill_id]
      skill_id = Skill.friendly.find(@params[:skill_id]).id
      filtered_programs = filtered_programs.joins(:visible_programs_skills).where('programs_skills.skill_id': skill_id)
    end

    if @params[:language_ids].present?
      language_ids = Language.where(slug: @params[:language_ids]).pluck(:id)
      filtered_programs = filtered_programs.joins(:languages_programs).where('languages_programs.language_id IN (?)',
                                                                             language_ids)
    end
    filtered_programs = filtered_programs.ordered_by_language(I18n.locale).decorate.uniq
  end

  def visible_programs
    @visible_programs  ||= Program
                           .visible
                           .includes([
                                       { image_cover_attachment: :blob },
                                       { author: { avatar_attachment: :blob } },
                                       :image_cover_attachment,
                                       :visible_programs_skills,
                                       :languages_programs,
                                       :languages,
                                       :author
                                     ])
  end

  def unavailable_program_ids_for_current_locale
    current_website_language = Language.find_by_code(I18n.locale)
    if current_website_language
      Program.visible.joins(:languages_programs)
             .where.not('languages_programs.language_id IN (?)', current_website_language.id)
             .where(only_show_in_available_languages: true)
             .pluck(:id)
    end
  end
end
