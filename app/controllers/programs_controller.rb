class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index search]
  before_action :set_callback_form_submission, only: [:show]
  protect_from_forgery except: [:search]

  def index
    @skills = Skill.all
    @featured_skill = Skill.find_by(id: params[:skill])
    @programs = scoped_programs
    editables_config = {
      value: Page.find_by_name('catalogue').editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def show
    @program = visible_programs.find(program_params[:id]).decorate
    @recommendation = @program.program_recommandation&.decorate
  end

  def search
    search_term = params[:programs][:searchTerm]
    filters = params[:programs][:activeFilters]
    @filtered_programs = Program.visible
    if filters.present?
      skill_ids = Skill.find_by_id(filters)
      binding.pry
      @filtered_programs = Program
                           .joins(:programs_skills)
                           .where(
                             'programs_skills.skill_id IN (?)',
                             skill_ids
                           )
    end
    if search_term.present?
      query = 'title ILIKE ? '\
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

  private

  def scoped_programs
    if params[:skill]
      @programs = Program
                  .joins(:programs_skills)
                  .where('programs_skills.skill_id': params[:skill])
                  .visible
                  .decorate
                  .uniq
    else
      visible_programs.decorate.uniq
    end
  end

  def visible_programs
    @visible_programs ||= Program.visible
  end

  def program_params
    params.permit(:id)
  end

  def set_callback_form_submission
    @callback_form_submission = CallbackFormSubmission.new
  end
end
