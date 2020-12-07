class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index]
  before_action :set_callback_form_submission, only: [:show]

  def index
    @category = Category.find_by(name: programs_params[:cat])
    @category ||= NullCategory.new
    editables_config = {
      description: [@category],
      long_description: [@category]
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def show
    editables_config = {
      value: Page.find_by_name("program").editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
    @program = Program.published.find(program_params[:id])
    @recommendation = Program.published.where.not(id: @program.id).last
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
