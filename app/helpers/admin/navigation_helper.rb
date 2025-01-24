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
        pages: 'fa-fw fa fa-file-text-o'
      }
      resources[resource.to_sym]
    end

    def navigation_items
      [
        {
          section: nil,
          items: ['back_to_app', 'stats']
        },
        {
          section: t('common.product.marketplace'),
          items: ['pages', 'app_styles', 'frequently_asked_questions']
        },
        {
          section: t('common.product.content'),
          items: ['catalogs', 'yunoo/courses', 'yunoo/paths', 'products', 'categories', 'skills', 'syncs', 'testimonials', 'rise_up/custom_headers']
        },
        {
          section: t('en.common.product.users_and_role'),
          items: ['managers', 'customers', 'authors', 'organizations', 'registrations', 'registration_requests', 'tickets', 'admin_import_from_lms_path', 'stripe']
        },
        {
          section: t('common.product.sales_and_billing'),
          items: ['payment_transactions', 'subscriptions', 'invoices', 'arguments', 'quotes']
        },
        {
          section: t('common.product.settings'),
          items: ['global_configs']
        }
      ]
    end
  end
end
