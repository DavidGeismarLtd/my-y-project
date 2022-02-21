class ProgramsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show index filter_programs]
  before_action :set_ticket, only: [:show]
  before_action :set_page, :set_programs, only: %i[index]

  def index
    @featured_language = Language.friendly.find(params[:language_id]) if params[:language_id]
    @featured_skill = Skill.friendly.find(params[:skill_id]) if params[:skill_id]
    editables_config = {
      value: Page.find_by_name('catalogue').editable_fields.includes([:text_translations])
    }
    @editables = EditableFieldsCollection.new(editables_config)
    respond_to do |format|
      format.js { render partial: 'programs/collection', locals: { programs: @programs } }
      format.html
    end
  end

  def show
    binding.pry
    resources = Program
                .joins(
                  :mobility_text_translations,
                  :mobility_string_translations
                )
                .where(
                  'mobility_text_translations.key': params[:search],
                  'mobility_text_translation.translatable_type': 'Program'
                ).or(
                  'mobility_string_translations.key': params[:search],
                  'mobility_string_translation.translatable_type': 'Program'
                )
    @program = Program.friendly.visible
                      .includes([
                                  { image_cover_attachment: :blob },
                                  { author: [{ avatar_attachment: :blob }, :string_translations] },
                                  { arguments: :string_translations },
                                  :sessions,
                                  :products,
                                  :author,
                                  :arguments,
                                  :languages,
                                  :products,
                                  :session_with_earliest_future_start_date,
                                  :session_with_earliest_future_end_date,
                                  :sessions_with_future_end_date_with_products,
                                  :sessions_with_future_end_date_without_products,
                                  :future_end_date_session_ordered_by_price_asc
                                ]).find(params[:id])

    @program = @program.decorate
    @is_present_in_cart = false
    products_from_future_sessions_ids = Product.where(
      item_type: 'Session',
      item_id: @program.sessions_with_future_end_date_with_products.pluck(:id)
    ).pluck(:id)

    product_from_program_id = Product.find_by(
      item_type: 'Program',
      item_id: @program.id
    )&.id

    product_ids_in_cart = session["cart_#{current_tenant.id}"]&.pluck('product_id') || []
    @current_cart_has_product = (product_ids_in_cart & (products_from_future_sessions_ids + [product_from_program_id.to_s]).uniq.compact).count.positive?
    @recommendations = @program.recommended_programs.decorate
  end

  private

  def set_page
    @page = Page.find_by_name('catalogue')
  end

  def set_programs
    @programs = FilterProgramsService.new(params).perform
  end

  def set_ticket
    @ticket = Ticket.new
  end
end
