class FilterProgramsService
  def initialize(params)
    @params = params
  end

  def perform
    filtered_programs = Program.visible.includes([
                                                   { image_cover_attachment: :blob },
                                                   { author: { avatar_attachment: :blob } },
                                                   :image_cover_attachment,
                                                   :sessions,
                                                   :languages_programs,
                                                   :languages,
                                                   :author
                                                 ])
    if @params[:skill_ids].present?
      filtered_programs = filtered_programs.joins(:programs_skills).where('programs_skills.skill_id': @params[:skill_ids])
    end
    if @params[:language_id]
      filtered_programs = filtered_programs.joins(:languages_programs).where('languages_programs.language_id': @params[:language_id])
    end
    if @params[:language_ids].present?
      filtered_programs = filtered_programs.joins(:languages_programs).where('languages_programs.language_id': @params[:language_ids])
    end
    filtered_programs = filtered_programs.decorate.uniq
  end
end
