class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index search]
  before_action :set_callback_form_submission, only: [:show]
  protect_from_forgery except: %i[search filter_programs]

  def index
    @featured_skill = Skill.find_by(id: params[:skill])
    @programs = scoped_programs
    editables_config = {
      value: Page.find_by_name('catalogue').editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def show
    @program = visible_programs.includes(%i[sessions author arguments]).find(program_params[:id]).decorate
    @recommendation = @program.program_recommandation&.decorate
  end

  def search
    search_term = params[:programs][:searchTerm]
    @filtered_programs = Program.visible
    if search_term.present?
      query = 'yunoo_title ILIKE ? '\
        'OR description ILIKE ? '\
        'OR headline ILIKE ?'
      @filtered_programs = @filtered_programs.where(
        query,
        "%#{search_term}%",
        "%#{search_term}%",
        "%#{search_term}%"
      )
    end
    @filtered_programs = @filtered_programs.decorate.uniq
  end

  def filter_programs
    # filter by theme
    @filtered_programs = Program.visible
    if eval(params[:skill_ids]).present?
      @filtered_programs = @filtered_programs.joins(:programs_skills).where('programs_skills.skill_id': eval(params[:skill_ids]))
    end
    if eval(params[:language_ids]).present?
      @filtered_programs = @filtered_programs.joins(:languages_programs).where('languages_programs.language_id': eval(params[:language_ids]))
    end
    @filtered_programs = @filtered_programs.decorate.uniq

    render partial: 'filter_programs', locals: { programs: @filtered_programs }
  end

  private

  def scoped_programs
    if params[:skill]
      @programs = Program
                  .joins(:programs_skills)
                  .where('programs_skills.skill_id': params[:skill])
                  .visible
                  .includes(programs_associations)
                  .decorate
                  .uniq
    else
      visible_programs.decorate.uniq
    end
  end

  def visible_programs
    @visible_programs ||= Program.visible.includes(programs_associations)
  end

  def programs_associations
    [{ image_cover_attachment: :blob }, { author: { avatar_attachment: :blob } }, :sessions]
  end

  def program_params
    params.permit(:id)
  end

  def set_callback_form_submission
    @callback_form_submission = CallbackFormSubmission.new
  end
end
