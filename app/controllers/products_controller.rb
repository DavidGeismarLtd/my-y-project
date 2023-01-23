class ProductsController < ApplicationController
  include DatalayerSupport
  include CartSupport
  helper_method :product, :products, :categories
  skip_before_action :authenticate_user!, only: %i[show index filter_products search]
  before_action :set_ticket, only: [:show]

  def index
    @featured_language = Language.friendly.find(params[:language_id]) if params[:language_id]
    @featured_skill = Skill.friendly.find(params[:skill_id]) if params[:skill_id]
    @featured_category = Category.friendly.find(params[:category_id]) if params[:category_id]
    editables_config = {
      value: editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def search
    respond_to do |format|
      format.js { render ProductComponent.with_collection(products) }
      format.html
    end
  end

  def show
    update_sessions_availabilities if product.learning_item.sessionable?

    @current_cart_has_product = current_cart_has_product?
    @recommendations = product.recommended_products.decorate
  end

  private

  def update_sessions_availabilities
    Sessions::UpdateSessionsAvailabilityJob.perform_later(product.id)
  end

  def product
    @product ||= Product.friendly.visible
                        .includes([
                                    { image_cover_attachment: :blob },
                                    { program: :author },
                                    { program: { courses_programs: :course } },
                                    { program: { author: [{ avatar_attachment: :blob }, :string_translations] } },
                                    { arguments: :string_translations },
                                    { program: :sessions },
                                    :arguments,
                                    :languages,
                                    :frequently_asked_questions
                                  ]).find(params[:id]).decorate
  end

  def categories
    @categories ||= Category.joins(:products).uniq
  end

  def page
    @page ||= Page.includes(editable_fields: :text_translations).find_by_name('catalogue')
  end

  def editable_fields
    @editable_fields ||= page.editable_fields
  end

  def products
    @products ||= Kaminari.paginate_array(
      FilterProductsService.call(params).decorate.uniq
    ).page(params[:page] || 1).per(10)
  end

  def product_ids_in_cart
    session["cart_#{current_tenant.id}"]&.pluck('product_id') || []
  end

  def current_cart_has_product?
    (product_ids_in_cart &
      [product.id.to_s].uniq.compact
    ).count.positive?
  end

  def set_ticket
    @ticket = Ticket.new
  end
end
