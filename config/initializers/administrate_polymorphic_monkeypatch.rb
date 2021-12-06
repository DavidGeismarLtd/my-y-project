require 'administrate/field/belongs_to'
require 'administrate/field/polymorphic'

Administrate::Field::Polymorphic.class_eval do
  def associated_resource_grouped_options
     classes.map do |klass|
       [I18n.t("activerecord.models.#{klass.to_s.underscore}.other"), candidate_resources_for(klass).map do |resource|
         [display_candidate_resource(resource), resource.to_global_id]
       end]
     end
   end
  def candidate_resources_for(klass)
    scope = options.try(:[], :scope).try(:[], klass.to_s.underscore.to_sym)
    return scope.call if scope

    order ? klass.order(order) : klass.all
  end
end
