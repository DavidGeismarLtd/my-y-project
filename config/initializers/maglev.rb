# frozen_string_literal: true

require 'maglev/get_page_fullpath_with_default_locale'
require 'maglev/translate_page_service'

Maglev.configure do |config|
  # Title of the Editor window
  config.title = 'Rise Up Monetisation Page builder'

  # Logo of the Editor (top left corner).
  # Put your custom logo in the app/assets/images folder of your Rails application.
  config.logo = ->(site) { site.siteable.global_config.favicon&.url || ActionController::Base.helpers.asset_path('favicon.svg') }

  # Favicon (window tab)
  # Put your custom favicon in the app/assets/images folder of your Rails application.
  config.favicon = ->(site) { site.siteable.global_config.favicon&.url || ActionController::Base.helpers.asset_path('favicon.svg') }

  # Primary color of the Editor
  # config.primary_color = '#7E6EDB'

  # Action triggered when clicking on the very bottom left button in the Editor
  # config.back_action = 'https://www.mysite.dev' # External url
  # config.back_action = :my_account_path # name of the route in your Rails application
  config.back_action = ->(site) { redirect_to main_app.admin_root_path }

  # I18n locale used in the Editor UI (by default, I18n.locale will be used)
  # config.ui_locale = 'fr' # make sure your locale has been registered in Rails.
  # config.ui_locale = :find_my_locale # name of any protected method from your Rails application controller
  config.ui_locale = ->(site) { site.siteable.global_config.backoffice_language }

  # Default locales of a site. By default, Maglev will use English (en).
  # This setting will only be used when creating the site.
  # If you want add more locales to your site, use the SetSiteLocalesService (https://docs.maglev.dev/guides/i18n).
  # The first locale of the array will be considered as the default locale of the site
  # config.default_site_locales = [
  #  { label: 'English', prefix: 'en' },
  #  { label: 'French', prefix: 'fr' }
  # ]

  # Editor UI authentication (https://docs.maglev.dev/guides/setup-authentication)
  # config.is_authenticated = :editor_allowed? # name of any protected method from your Rails application controller
  # config.is_authenticated = ->(site) { current_user&.role == 'editor' }

  config.is_authenticated = ->(site) { current_user&.admin? && current_user.account_id == current_account.id }

  # Admin UI authentication (https://docs.maglev.dev/guides/setup-authentication)
  config.admin_username = Rails.env.production? ? ENV.fetch('MAGLEV_ADMIN_USERNAME') : nil
  config.admin_password = Rails.env.production? ? ENV.fetch('MAGLEV_ADMIN_PASSWORD') : nil

  # Uploader engine (:active_storage is only supported for now)
  config.uploader = :active_storage

  # Collections mapping (https://docs.maglev.dev/guides/setup-collections)
  config.collections = {
    products: {
      model: 'Product',
      fetch_method_name: :maglev_fetch_products,
      fields: {
        label: :maglev_label,
        image: :maglev_image
      }
    },
    rise_up_trainings: {
      model: 'RiseUp::Training',
      fetch_method_name: :maglev_fetch_rise_up_trainings,
      fields: {
        label: :maglev_label,
        image: :maglev_image
      }
    },
    moodle_courses: {
      model: 'Moodle::Course',
      fetch_method_name: :maglev_fetch_courses,
      fields: {
        label: :maglev_label,
        image: :maglev_image
      }
    },
    categories: {
      model: 'Category',
      fetch_method_name: :maglev_fetch_categories,
      fields: {
        label: :maglev_label,
        image: :maglev_image
      }
    },
    testimonials: {
      model: 'Testimonial',
      fetch_method_name: :maglev_fetch_testimonials,
      fields: {
        label: :maglev_label,
        image: :maglev_image
      }
    }
  }

  # Let your content editors references existing pages of your application but
  # not served/rendered by Maglev.
  # config.static_pages = [
  #   {
  #     title: { en: 'Products', fr: 'Produits' },
  #     path: { en: 'products', fr: 'fr/produits' }
  #   },
  #   {
  #     title: { en: 'Authentication', fr: 'Authentification' },
  #     path: { en: 'sign_in', fr: 'fr/sign_in' }
  #   }
  # ]

  # Prevent the content editors to create pages sharing the same path with other
  # existing pages of the application.
  # config.reserved_paths = %w(products sign-in search)

  config.services = {
    get_page_fullpath: ::Maglev::GetPageFullpathWithDefaultLocale,
    translate_page: ::Maglev::TranslatePageService
  }
end