# frozen_string_literal: true

module Admin
  module NavigationHelper
    # ADMIN_RESOURCE_ICONS = {
    #   global_configs: 'fa fa-cogs',
    #   products: 'fa fa-shopping-cart',
    #   app_styles: 'fa fa-paint-brush',
    # }
    def show_has_many_new_button?(field)
      classified_attr = field.attribute.to_s.singularize.classify
      return false unless Object.const_defined?(classified_attr)

      authorized_action?(classified_attr.constantize.new, :new)
    end

    def should_display_sync_lms_button?(account)
      (account.demo? && account.has_lms_not_yunoo?) || ((account.self_register && account.registrations.empty?) && account.has_lms?)
    end

    def sidebar_class
      if controller_name == 'stats' && action_name == 'index'
        'sidebar-left'
      else
        'sidebar-right'
      end
    end

    def lms_styles(lms)
      case lms
      when 'rise_up'
        'background-color: #F37D78; color: white;'
      when 'three_sixty_learning'
        'background-color: #18575D; color: white;'
      when 'moodle'
        'background-color: #F27E22; color: #F5F5F5'
      when 'canvas_instructure'
        'background-color: #E62328; color: #FFFFFF'
      end
    end

    def admin_resource_icons(resource)
      resources = {
        syncs: 'fa-fw fa fa-sync',
        stats: 'fa-fw fa fa-bar-chart',
        global_configs: 'fa-fw fa fa-cogs',
        products: 'fa-fw fa fa-shopping-cart',
        app_styles: 'fa-fw fa fa-paint-brush',
        catalogs: 'fa-fw fa fa-book',
        entities: 'fa-fw fa-solid fa-handshake',
        'yunoo/paths': 'fa-fw fa fa-road',
        'yunoo/courses': 'fa-fw fa fa-book',
        'three_sixty_learning/programs': 'fa-fw fa fa-graduation-cap',
        'three_sixty_learning/paths': 'fa-fw fa fa-road',
        'three_sixty_learning/path_sessions': 'fa-fw fa fa-road',
        'three_sixty_learning/groups': 'fa-fw fa fa-users',
        'three_sixty_learning/courses': 'fa-fw fa fa-book',
        'three_sixty_learning/sessions': 'fa-fw fa fa-book',
        'moodle/courses': 'fa-fw fa fa-book',
        'rise_up/custom_headers': 'fa-fw fas fa-pencil-alt',
        group_items: 'fa-fw fa fa-book',
        courses_programs: 'fa-fw fa fa-book',
        steps: 'fa-fw fa fa-book',
        registration_requests: 'fa-fw fa fa-user-plus',
        invoices: 'fa-fw fa fa-file-text-o',
        quotes: 'fa-fw fa fa-ticket',
        skills: 'fa-fw fa fa-certificate',
        subscriptions: 'fa-fw fa fa-credit-card',
        languages: 'fa-fw fa fa-language',
        authors: 'fa-fw fas fa-chalkboard-teacher',
        arguments: 'fa-fw fa fa-commenting',
        organization_owners: 'fa-fw fa fa-user',
        testimonials: 'fa-fw fas fa-user-check',
        frequently_asked_questions: 'fa-fw fa fa-question-circle',
        categories: 'fa-fw fa fa-tags',
        categories_products: 'fa-fw fa fa-tags',
        learning_items_skills: 'fa-fw fa fa-tags',
        tickets: 'fa-fw fa fa-ticket',
        training_budget_transactions: 'fa-fw fa fa-ticket',
        organizations: 'fa-fw fa fa-building',
        organization_credits: 'fa-fw fa fa-ticket',
        collaborators: 'fa-fw fa fa-user',
        registrations: 'fa-fw fa fa-user',
        billing_details: 'fa-fw fa fa-credit-card',
        customers: 'fa-fw fa fa-user',
        payment_transactions: 'fa-fw fas fa-money-check-alt',
        forced_revocation_links: 'fa-fw fa fa-ticket',
        managers: 'fa-fw fas fa-user-cog',
        pages: 'fa-fw fa fa-file-text-o',
        opportunities: 'fa-solid fa-solid fa-business-time',
      }
      resources[resource.to_sym]
    end

    def should_display_back_to_list_button(resource_klass)
      case resource_klass.to_s
      when 'Catalog'
        current_tenant.catalog_mode_multi?
      when 'GlobalConfig'
        false
      when 'AccountOwner'
        false
      else
        true
      end
    end

    def navigation_item_route(resource)
      return edit_admin_global_config_path(GlobalConfig.first) if resource == 'global_configs'

      return edit_admin_catalog_path(Catalog.first) if resource == 'catalogs' && current_tenant.catalog_mode_single?

      if resource == 'app_styles' && @current_account.maglev_site
        return maglev.editor_url(site_handle: @current_account.maglev_site.handle,
                                 locale: @current_account.default_language_code, path: 'index')
      end

      case resource
      when 'app_styles'
        edit_admin_app_style_path(AppStyle.first)
      else
        resource_index_route(resource)
      end
    end

    def navigation_display_item_name(resource, resource_name)
      if resource_name == 'catalogs' && current_tenant.catalog_mode_single?
        return display_resource_name(resource).singularize
      end

      if resource_name == 'stats'
        return I18n.t('menu.dashboard')
      end

      if resource_name == 'global_configs'
        return I18n.t('activerecord.models.global_config.one')
      end

      return t('admin.page_builder') if resource_name == 'app_styles' && @current_account.maglev_site

      display_resource_name(resource)
    end

    def navigation_items
      [
        {
          section: nil,
          items: ['stats']
        },
        {
          section: t('common.product.marketplace'),
          items: %w[pages app_styles frequently_asked_questions]
        },
        {
          section: t('common.product.content'),
          items: ['catalogs', 'yunoo/courses', 'yunoo/paths', 'products', 'categories', 'skills', 'syncs',
                  'testimonials', 'rise_up/custom_headers']
        },
        {
          section: t('common.product.users_and_role'),
          items: %w[managers customers authors organizations entities registrations registration_requests
                    tickets admin_import_from_lms_path stripe]
        },
        {
          section: t('common.product.sales_and_billing'),
          items: %w[opportunities payment_transactions subscriptions invoices arguments quotes]
        },
        {
          section: t('common.product.settings'),
          items: ['global_configs']
        }
      ]
    end
  end
end
