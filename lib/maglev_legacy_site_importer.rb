require 'liquid'

module MaglevLegacySiteImporter
  class PagesDrop < ::Liquid::Drop
    def initialize(account)
      @account = account
    end

    def liquid_method_missing(name)
      page = @account.pages.find_by(name: name)
      PageEditableFieldsDrop.new(page)
    end
  end

  class PageEditableFieldsDrop < ::Liquid::Drop
    def initialize(page)
      @page = page
    end

    def liquid_method_missing(label)
      editable_field(label)
      &.value(locale: Maglev::I18n.current_locale)
      &.gsub("\n", ' ')
      &.gsub(/\s+/, ' ')
      &.strip
      &.to_json
      &.gsub(/^\"(.+)\"$/m, '\1')
    end

    private

    def editable_field(label)
      @page&.editable_fields&.find_by(label: label)
    end
  end

  class ConfigDrop < ::Liquid::Drop
    def initialize(account)
      @account = account
      @global_config = account.global_config
    end

    def liquid_method_missing(attribute)
      @global_config.public_send(attribute.to_sym)
    end

    def show_filters_on_homepage
      @global_config.show_filters_on_homepage && (skills? || languages?)
    end

    private

    def skills?
      @account.active_skills_filter && @account.skills.includes(:string_translations).visible_in_published_products.present?
    end

    def languages?
      @account.active_languages_filter && @account.languages.in_published_products(Maglev::I18n.current_locale).count > 1
    end
  end

  class StyleDrop < ::Liquid::Drop
    ATTRIBUTES = %i[primary_font base_text_color btn_primary_background_color btn_primary_text_color
      btn_secondary_background_color btn_secondary_text_color
      btn_tertiary_background_color btn_tertiary_text_color
      background_gradient_start background_gradient_end text_color_on_gradient
      callback_modal_background callback_modal_text_color
    ]

    def initialize(account)
      @app_style = account.app_style
    end

    def primary_font
      'Raleway'
    end

    def liquid_method_missing(attribute)
      return nil unless ATTRIBUTES.include?(attribute.to_sym)
      @app_style.public_send(attribute.to_sym)
    end
  end

  class Assets
    include Maglev::Engine.routes.url_helpers

    def initialize(account, site)
      @account = account
      @site = site
      @asset_host = Maglev::AppContainer.new.config.asset_host
      @assets = []
    end

    def upload!
      {
        logo: create_asset(@account.app_style.app_logo),
        mobile_logo: create_asset(@account.app_style.logo_1x1),
        footer_logo: create_asset(@account.app_style.app_logo_footer)
      }
    end

    private

    def create_asset(image)
      puts 'Uploading image...'
      puts image.filename.to_s
      return '' unless image.attached?

      asset = @site.assets.create!(
        filename: image.filename.to_s,
        content_type: image.content_type,
        file: { 
          io: StringIO.new(image.download), 
          filename: image.filename.to_s, 
          content_type: image.content_type 
        }
      )
      @assets << asset

      (@asset_host + "/maglev" + public_asset_path(asset))
    end
  end
end
