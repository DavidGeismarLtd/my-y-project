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
    @program = visible_programs.find(program_params[:id])
    @recommendation = visible_programs.where.not(id: @program.id).last
  end

  def category
    Category.find_by(name: programs_params[:cat]) || NullCategory.new
  end

  def programs
    return visible_programs.uniq if category.is_a?(NullCategory)

    visible_programs.where(category: category).uniq
  end

  private

  def visible_programs
    @visible_programs ||= Program.visible.with_product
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
