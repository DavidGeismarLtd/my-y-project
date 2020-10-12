class ProgramsController < ApplicationController
  before_action :set_callback_form_submission, only: [:show]

  def index
    @category = Category.find_by(name: programs_params[:cat])
    @category ||= NullCategory.new
  end

  def show
    @program = Program.find(program_params[:id])
    @template_360 = @program.get_360_template
    @course_structure = CourseStructure.new(@template_360.elements)
    @recommendation = Program.where.not(id: @program.id).last
  end

  private

  def programs_params
    params.permit(:cat)
  end

  def program_params
    params.permit(:id)
  end

  def set_callback_form_submission
    @callback_form_submission = CallbackFormSubmission.new
  end
end
