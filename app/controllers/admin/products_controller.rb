module Admin
  class ProductsController < Admin::ApplicationController
    include AdministrateExportable::Exporter
    before_action :setup_redirection, only: [:show]

    def read_param_value(data)
      if data.is_a?(ActionController::Parameters) && data[:type] == PublicationStatusField.to_s
        data.delete(:type)
        data.transform_values { |v| v == '1' }
      elsif data.is_a?(ActionController::Parameters) && data[:type] == PriceCurrenciesField.to_s
        data.delete(:type)
        transform_values_to_int(data)
      else
        super
      end
    end

    # what we receive for price_cents_currencies
    # "price_cents_currencies"=>{"product_prices_attributes"=>{"0"=>{"currency"=>"USD", "price_without_tax_cents"=>"10000", "price_with_tax_cents"=>"12000"}, "1"=>{"currency"=>"GBP", "price_without_tax_cents"=>"8000", "price_with_tax_cents"=>"9998"}}},
    def update
      params['product']['price_cents_currencies_attributes'].permit!
      super
    end

    def transform_values_to_int(currency_options)
      currency_options.each do |_curr, options|
        options.transform_values! do |value|
          if value.is_a?(ActionController::Parameters)
            transform_values_to_int(value)
          elsif value =~ /\A-?\d+\z/
            value.to_i
          else
            value
          end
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
          [
            'mobility_string_translations.value ILIKE :search OR :search = ANY(regexp_split_to_array(slug, \'-\'))',
            { search: "%#{search_term}%" }
          ]
        )
        .distinct
    end

    def show_search_bar?
      true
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
