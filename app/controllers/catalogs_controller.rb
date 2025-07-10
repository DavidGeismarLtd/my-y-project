class CatalogsController < ApplicationController
  helper_method :products
  skip_before_action :authenticate_user!, only: %i[show default]

  def show
    @catalog = Catalog.friendly.find(params[:id])
    authenticate_user! if @catalog.access_type_private?
    authorize @catalog
  end

  def default
    @catalog = Catalog.find_by(is_default: true)
    authenticate_user! if @catalog.access_type_private?
    # authorize @catalog
    render :show
  end

  def products
    cache_key = FilterProductsService.build_cache_keys @current_account.id, params, @catalog.id
    @products ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 6.hours) do
      FilterProductsService
        .call(params, @catalog.products.published_in_current_locale.ordered.recent_first)
        .includes(Product.index_page_associations)
        .uniq.to_a
    end
  end
end
