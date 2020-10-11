class TrainingsController < ApplicationController
  before_action :set_callback_form_submission, only: [:show]

  def index
    @category = Category.find_by(name: trainings_params[:cat])
    @category ||= NullCategory.new
  end

  def show
    @training = Training.find(training_params[:id])
    @template_360 = @training.get_360_template
    @course_structure = CourseStructure.new(@template_360.elements)
    @recommendation = Training.where.not(id: @training.id).last
  end

  private

  def trainings_params
    params.permit(:cat)
  end

  def training_params
    params.permit(:id)
  end

  def set_callback_form_submission
    @callback_form_submission = CallbackFormSubmission.new
  end
end
