class ProgramsController < ApplicationController
  before_action :set_callback_form_submission, only: [:show]

  helper_method :programs

  def index
    editables_config = {
      value: Page.find_by_name('catalogue').editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def show
    editables_config = {
      value: Page.find_by_name('program').editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    @program = visible_programs.find(program_params[:id])
    @open_sessions = @program.sessions.with_product.select(&:open_for_new_registrations?)
    @recommendation = @program.program_recommandation
  end

  def programs
    visible_programs.uniq
  end

  private

  def visible_programs
    @visible_programs ||= Program.visible.with_product
  end

  def program_params
    params.permit(:id)
  end

  def set_callback_form_submission
    @callback_form_submission = CallbackFormSubmission.new
  end
end
