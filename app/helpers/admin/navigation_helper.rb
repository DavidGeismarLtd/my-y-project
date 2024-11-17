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

    def should_display_sync_lms_button?
      (current_tenant.demo? && current_tenant.has_lms_not_yunoo?) || ((current_tenant.self_register && current_tenant.registrations.empty?) && current_tenant.has_lms?)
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
        syncs: 'fa fa-sync',
        stats: 'fa fa-bar-chart',
        global_configs: 'fa fa-cogs',
        products: 'fa fa-shopping-cart',
        app_styles: 'fa fa-paint-brush',
        catalogs: 'fa fa-book',
        'yunoo/paths': 'fa fa-road',
        'yunoo/courses': 'fa fa-book',
        'three_sixty_learning/programs': 'fa fa-graduation-cap',
        'three_sixty_learning/paths': 'fa fa-road',
        'three_sixty_learning/path_sessions': 'fa fa-road',
        'three_sixty_learning/groups': 'fa fa-users',
        'three_sixty_learning/courses': 'fa fa-book',
        'three_sixty_learning/sessions': 'fa fa-book',
        'moodle/courses': 'fa fa-book',
        'rise_up/custom_headers': 'fas fa-pencil-alt',
        group_items: 'fa fa-book',
        courses_programs: 'fa fa-book',
        steps: 'fa fa-book',
        registration_requests: 'fa fa-user-plus',
        invoices: 'fa fa-file-text-o',
        quotes: 'fa fa-ticket',
        skills: 'fa fa-certificate',
        subscriptions: 'fa fa-credit-card',
        languages: 'fa fa-language',
        authors: 'fas fa-chalkboard-teacher',
        arguments: 'fa fa-commenting',
        organization_owners: 'fa fa-user',
        testimonials: 'fas fa-user-check',
        frequently_asked_questions: 'fa fa-question-circle',
        categories: 'fa fa-tags',
        categories_products: 'fa fa-tags',
        learning_items_skills: 'fa fa-tags',
        tickets: 'fa fa-ticket',
        training_budget_transactions: 'fa fa-ticket',
        organizations: 'fa fa-building',
        organization_credits: 'fa fa-ticket',
        collaborators: 'fa fa-user',
        registrations: 'fa fa-user',
        billing_details: 'fa fa-credit-card',
        customers: 'fa fa-user',
        payment_transactions: 'fas fa-money-check-alt',
        forced_revocation_links: 'fa fa-ticket',
        managers: 'fas fa-user-cog',
        pages: 'fa fa-file-text-o'
      }
      resources[resource.to_sym]
    end
  end
end
