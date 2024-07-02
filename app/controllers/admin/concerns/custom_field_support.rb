module Admin
  # custom field support
  module CustomFieldSupport
    extend ActiveSupport::Concern

    included do
      before_action :set_custom_fields, only: %i[create update]
    end

    def set_custom_fields
      custom_fields_params = begin
        params.require(:custom_fields).permit!
      rescue StandardError
        {}
      end
      custom_fields_params.each do |definition_id, value|
        resource.custom_field_values.find_or_initialize_by(
          custom_field_definition_id: definition_id
        ).update(value:)
      end
    end

    private

    def resource_params
      params.require(resource_name).permit(dashboard.permitted_attributes + [custom_field_field_params])
    end

    def custom_field_field_params
      { custom_field_values_attributes: %i[custom_field_definition_id value _destroy] }
    end
  end
end
