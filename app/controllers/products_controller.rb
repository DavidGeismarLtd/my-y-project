class ProductsController < ApplicationController
  include DatalayerSupport
  include CartSupport
  helper_method :product, :products, :paginated_products
  skip_before_action :authenticate_user!, only: %i[show index filter_products search]
  before_action :set_ticket, only: [:show]

  def index
    featured_language_cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, domain, subdomain, 'featured_language',
                                                                            params[:language_id]
    if params[:language_id]
      @featured_language = ::Cache::Service.instance.fetch(featured_language_cache_key, expires_in: 12.hours) do
        Language.friendly.find(params[:language_id])
      end
    end

    featured_skill_cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, domain, subdomain, 'featured_skill',
                                                                         params[:skill_id]
    if params[:skill_id]
      @featured_skill = ::Cache::Service.instance.fetch(featured_skill_cache_key, expires_in: 12.hours) do
        Skill.friendly.find(params[:skill_id])
      end
    end

    featured_category_cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, domain, subdomain, 'featured_category',
                                                                            params[:skill_id]
    if params[:category_id]
      @featured_category = ::Cache::Service.instance.fetch(featured_category_cache_key, expires_in: 12.hours) do
        Category.friendly.find(params[:category_id])
      end
    end

    editables_config = {
      value: editable_fields
    }
    @editables = EditableFieldsCollection.new(editables_config)
  end

  def search; end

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
    @product ||= Product
                 .friendly
                 .visible
                 .includes(
                   Product.show_page_associations
                 ).find(params[:id]).decorate
  end

  def page
    cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, domain, subdomain, 'page', 'catalogue'
    @page ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      Page.includes(editable_fields: :text_translations).where(name: 'catalogue').to_a.first
    end
    @page
  end

  def editable_fields
    cache_key = ::Cache::Service.instance.build_cache_key @current_account.id, domain, subdomain, 'page',
                                                          'editable_fields'
    @page = page if @page.nil?
    @editable_fields ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      page.editable_fields
    end
  end

  def paginated_products
    @paginated_products ||= Kaminari.paginate_array(products).page(params[:page] || 1).per(10)
  end

  def products
    cache_key = FilterProductsService.build_cache_keys @current_account.id, domain, subdomain, params
    ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      FilterProductsService
        .call(params)
        .includes(Product.index_page_associations)
        .decorate.uniq.to_a
    end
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
