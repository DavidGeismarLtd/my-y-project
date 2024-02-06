module Maglev::ShopHelper
  def maglev_shop_02_products
    cache_key = FilterProductsService.build_cache_keys(current_tenant.id, {})
    ::Cache::Service.instance.fetch(cache_key, expires_in: 6.hours) do
      FilterProductsService.call({}).includes(Product.index_page_associations).uniq.to_a
    end
  end
end
