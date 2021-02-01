class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index]
  before_action :set_callback_form_submission, only: [:show]

  helper_method :programs, :category

  def index
    editables_config = {
      description: [category],
      long_description: [category]
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def show
    editables_config = {
      value: Page.find_by_name('program').editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    @program = published_programs.find(program_params[:id])
    @recommendation = published_programs.where.not(id: @program.id).last
  end

  def category
    Category.find_by(name: programs_params[:cat]) || NullCategory.new
  end

  def programs
    return published_programs.uniq if category.is_a?(NullCategory)

    published_programs.where(category: category).uniq
  end

  private

  def published_programs
    @published_programs ||= Program.published.with_product.with_future_sessions
  end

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
