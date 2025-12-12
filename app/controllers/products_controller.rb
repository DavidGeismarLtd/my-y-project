class ProductsController < ApplicationController
  include DatalayerSupport
  include CartSupport
  helper_method :product, :products, :paginated_products
  skip_before_action :authenticate_user!, only: %i[show index filter_products search]
  before_action :set_ticket, only: [:show]
  include CatalogAccessVerification

  def index
    if params[:language_id]
      featured_language_cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, 'featured_language',
                                                                              params[:language_id]
      @featured_language = ::Cache::Service.instance.fetch(featured_language_cache_key, expires_in: 12.hours) do
        Language.friendly.find(params[:language_id])
      end
    end

    if params[:skill_id]
      featured_skill_cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, 'featured_skill',
                                                                           params[:skill_id]
      @featured_skill = ::Cache::Service.instance.fetch(featured_skill_cache_key, expires_in: 12.hours) do
        Skill.friendly.find(params[:skill_id])
      end
    end

    if params[:category_id]
      featured_category_cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, 'featured_category',
                                                                              params[:category_id]
      @featured_category = ::Cache::Service.instance.fetch(featured_category_cache_key, expires_in: 12.hours) do
        Category.friendly.find(params[:category_id])
      end
    end

    editables_config = {
      value: editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def search
  end

  def show
    update_sessions_availabilities if product.available_sessions.present?

    @current_cart_has_product = current_cart_has_product?
    @recommendations = product.recommended_products
    price_result = FetchDisplayPriceService.call(product, helpers.current_currency.code)
    @local_price = price_result[:price_cents]
    @display_currency = price_result[:currency_code]
  end

  private

  def update_sessions_availabilities
    Sessions::UpdateSessionsAvailabilityJob.perform_later(product.id, current_tenant.id)
  end

  def product
    @product ||= Product
                 .includes(show_page_associations)
                 .friendly
                 .published_in_locale
                 .find(params[:id])
  end

  def show_page_associations
    product = Product.friendly.find(params[:id])
    if product.learning_item&.has_course_content?
      return Product.show_page_associations.push(
        { learning_item: product.learning_item.preload_course_content_associations }
      )
    end
    Product.show_page_associations
  end

  def page
    cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, 'pages', 'catalogue'
    @page ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      Page.includes({ editable_fields: :text_translations }, :string_translations,
                    :text_translations).find_by(name: 'catalogue')
    end
    @page
  end

  def editable_fields
    @page = page if @page.nil?
    cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, 'pages', @page.name, 'editable_fields'
    @editable_fields ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      page.editable_fields
    end
  end

  def paginated_products
    @paginated_products ||= Kaminari.paginate_array(products).page(params[:page] || 1).per(10)
  end

  def products
    cache_key = FilterProductsService.build_cache_keys @current_account.id, params
    @products ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 6.hours) do
      FilterProductsService
        .call(params, product_scope)
        .includes(Product.index_page_associations)
        .uniq.to_a
    end
  end

  def product_scope
    @catalog.products.published_in_current_locale.ordered.recent_first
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
