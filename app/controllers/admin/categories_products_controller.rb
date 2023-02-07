module Admin
  class CategoriesProductsController < Admin::ApplicationController
    def after_resource_destroyed_path(_requested_resource)
      { action: :index, controller: :products }
    end
  end
end
