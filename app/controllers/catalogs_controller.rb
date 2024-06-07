class CatalogsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show default]
  def show
    @catalog = Catalog.friendly.find(params[:id])
    authorize @catalog
  end

  def default
    @catalog = Catalog.find_by(is_default: true)
    # authorize @catalog
    render :show
  end
end
