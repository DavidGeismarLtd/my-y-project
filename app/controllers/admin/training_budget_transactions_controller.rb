module Admin
  class TrainingBudgetTransactionsController < Admin::ApplicationController
    def new_resource
      resource_class.new(organization_id: params[:organization_id])
    end

    def valid_action?(name, resource = resource_class)
      %w[].exclude?(name.to_s) && super
    end

    def after_resource_created_path(requested_resource)
      [namespace, requested_resource.organization]
    end
  end
end
