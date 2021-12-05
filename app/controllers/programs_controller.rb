class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index filter_programs]
  before_action :set_ticket, only: [:show]
  before_action :set_skills, :set_languages, :set_programs, only: %i[index]

  def index
    @featured_language = Language.friendly.find(params[:language_id]) if params[:language_id]
    @featured_skill = Skill.friendly.find(params[:skill_id]) if params[:skill_id]
    editables_config = {
      value: Page.find_by_name('catalogue').editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    respond_to do |format|
      format.js { render partial: 'programs/collection', locals: { programs: @programs } }
      format.html { render 'index' }
    end
  end

  def show
    @program = Program.friendly.visible
                      .includes([
                                  { image_cover_attachment: :blob },
                                  { author: { avatar_attachment: :blob } },
                                  :sessions,
                                  :author,
                                  :arguments,
                                  :languages
                                ]).find(params[:id]).decorate
    @recommendation = @program.program_recommandation&.decorate
  end

  private

  def languages; end

  def set_skills
    @skills = Skill.joins(:programs_skills).uniq
  end

  def set_languages
    @languages = Program.published_available_languages_cached(current_tenant)
  end

  def set_programs
    @programs = FilterProgramsService.new(params).perform
  end

  def set_ticket
    @ticket = Ticket.new
  end
end
