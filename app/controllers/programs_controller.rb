class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index search]
  before_action :set_callback_form_submission, only: [:show]
  protect_from_forgery except: [:search]

  def index
    @skills = Skill.all
    @programs = visible_programs.decorate.uniq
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
    query = 'title ILIKE ? '\
      'OR description ILIKE ? '\
      'OR headline ILIKE ?'
    @filtered_programs = Program.where(
      query,
      "%#{search_term}%",
      "%#{search_term}%",
      "%#{search_term}%"
    ).decorate
  end

  private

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
