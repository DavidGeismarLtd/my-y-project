class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index filter_programs]
  before_action :set_ticket, only: [:show]
  before_action :set_programs, only: %i[index]
  # protect_from_forgery except: %i[search filter_programs]

  def index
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

  def set_programs
    @programs = FilterProgramsService.new(params).perform
  end

  def set_ticket
    @ticket = Ticket.new
  end
end
