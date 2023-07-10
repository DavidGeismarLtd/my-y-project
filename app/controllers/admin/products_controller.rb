module Admin
  class ProductsController < Admin::ApplicationController
    include AdministrateExportable::Exporter
    before_action :setup_redirection, only: [:show]
    def update
      Mobility.with_locale @translation_locale do
        # FIXME: assign_attributes creating many to many relation
        # we need to use this hack because
        # bug in rails assign_attributes creates associations before saving !
        # https://github.com/rails/rails/issues/17368
        # when we save afterward we get a validation error for recommended_programs...
        # USE A SINGLE TRANSACTION FOR THIS OPERATION
        # AND CHECK FOR EXISTENCE OF PRODUCT_IDS
        recommended_product_params = {
          recommended_product_ids: resource_params['recommended_product_ids']
        }
        requested_resource.assign_attributes(resource_params.except(:recommended_product_ids))
        requested_resource.current_locale_to_validate = params[:translation_locale] if params[:translation_locale]
        if requested_resource.save && requested_resource.update(recommended_product_params)
          redirect_to(
            [namespace, requested_resource],
            notice: translate_with_resource('update.success')
          )
        else
          render :edit, locals: {
            page: Administrate::Page::Form.new(
              dashboard,
              requested_resource
            )
          }
        end
      end
    end

    def index
      authorize_resource(resource_class)
      search_term = params[:search].to_s.strip
      resources = if search_term.present?
                    scoped_resource_on_search_term(search_term)
                  else
                    scoped_resource
                  end
      resources = apply_collection_includes(resources)
      resources = order.apply(resources)
      resources = resources.page(params[:_page]).per(records_per_page)
      page = Administrate::Page::Collection.new(dashboard, order:)

      render locals: {
        resources:,
        search_term:,
        page:,
        show_search_bar: show_search_bar?
      }
    end

    def scoped_resource_on_search_term(search_term)
      scoped_resource
        .joins(
          :string_translations
        ).where(
          'mobility_string_translations.translatable_type': 'Product',
          'mobility_string_translations.key': 'yunoo_title'
        )
        .where(
          ['mobility_string_translations.value ILIKE ?', "%#{search_term}%"]
        )
        .distinct
    end

    def show_search_bar?
      true
    end

    def create
      Mobility.with_locale @translation_locale do
        recommended_product_params = {
          recommended_product_ids: resource_params['recommended_product_ids']
        }
        resource = resource_class.new(resource_params.except(:recommended_product_ids))
        authorize_resource(resource)
        if resource.save && resource.update(recommended_product_params)
          redirect_to(
            [namespace, resource],
            notice: translate_with_resource('create.success')
          )
        else
          render :new, locals: {
            page: Administrate::Page::Form.new(dashboard, resource)
          }, status: :unprocessable_entity
        end
      end
    end

    def detach_image_cover
      image_cover = requested_resource.image_cover
      image_cover.purge
      requested_resource.save(validate: false)
      flash[:success] = I18n.t(
        'admin.programs.image_cover_purge.success'
      )
      redirect_back(fallback_location: requested_resource)
    end

    def detach_image_cover_3x1
      image_cover = requested_resource.image_cover_3x1
      image_cover.purge
      requested_resource.save(validate: false)
      flash[:success] = I18n.t(
        'admin.programs.image_cover_purge.success'
      )
      redirect_back(fallback_location: requested_resource)
    end

    def detach_image_cover_2x1
      image_cover = requested_resource.image_cover_2x1
      image_cover.purge
      requested_resource.save(validate: false)
      flash[:success] = I18n.t(
        'admin.programs.image_cover_purge.success'
      )
      redirect_back(fallback_location: requested_resource)
    end

    def detach_image_cover_5x2
      image_cover = requested_resource.image_cover_5x2
      image_cover.purge
      flash[:success] = I18n.t(
        'admin.programs.image_cover_purge.success'
      )
      redirect_back(fallback_location: requested_resource)
    end

    def detach_course_program_pdf
      image_cover = requested_resource.course_program_pdf
      image_cover.purge
      flash[:success] = I18n.t(
        'admin.programs.image_cover_purge.success'
      )
      redirect_back(fallback_location: requested_resource)
    end

    def setup_redirection
      params[:after_action_redirect] =
        admin_product_path(id: params[:id], translation_locale: params[:translation_locale])
    end
  end
end
