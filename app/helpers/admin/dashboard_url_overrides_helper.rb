module Admin::DashboardUrlOverridesHelper
  AUTO_INJECTED_PARAMS = %i[after_action_redirect].freeze
  %i[
    courses_program
    program
    product
    author
    page
    argument
    programs_skill
    learning_items_skills
    training_budget_transactions
    organization_credits
  ].each do |resource_name|
    {
      edit: 'edit_',
      show: ''
    }.each do |action, preffix|
      define_method("#{preffix}admin_#{resource_name}_path") do |resource, opts = {}|
        send(
          "#{preffix}admin_#{resource_name}_url",
          resource,
          opts.merge(
            only_path: true,
            translation_locale: params[:translation_locale] || current_tenant.default_locale
          )
        )
      end

      define_method("#{preffix}admin_#{resource_name}_url") do |resource, opts = {}|
        options = opts.merge(
          controller: resource_name.to_s.pluralize,
          action: action,
          id: resource.id,
          translation_locale: params[:translation_locale] || current_tenant.default_locale
        )
        AUTO_INJECTED_PARAMS.each do |key|
          options[key] = params[key] if params[key]
        end
        url_for options
      end
    end

    define_method("new_admin_#{resource_name}_path") do |opts = {}|
      send(
        "new_admin_#{resource_name}_url",
        opts.merge(only_path: true)
      )
    end

    define_method("new_admin_#{resource_name}_url") do |opts = {}|
      options = opts.merge(
        controller: resource_name.to_s.pluralize,
        action: :new
      )
      AUTO_INJECTED_PARAMS.each do |key|
        options[key] = params[key] if params[key]
      end
      url_for options
    end
  end
end
