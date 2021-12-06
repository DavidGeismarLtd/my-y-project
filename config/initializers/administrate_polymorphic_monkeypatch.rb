require 'administrate/field/belongs_to'
require 'administrate/field/polymorphic'

Administrate::Field::Polymorphic.class_eval do
  def candidate_resources_for(klass)
    scope = options.try(:[], :scope).try(:[], klass.to_s.underscore.to_sym)
    return scope.call if scope

    order ? klass.order(order) : klass.all
  end
end
