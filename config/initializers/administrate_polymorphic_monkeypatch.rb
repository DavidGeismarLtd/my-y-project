require 'administrate/field/belongs_to'
require 'administrate/field/has_many'
require 'administrate/field/polymorphic'
require 'administrate/field/number'

Administrate::Field::Polymorphic.class_eval do
  def associated_resource_grouped_options
    classes.map do |klass|
       [I18n.t("activerecord.models.#{klass.to_s.underscore}.other"), candidate_resources_for(klass).map do |resource|
         [display_candidate_resource(resource), resource.to_global_id]
       end]
     end
  end

  def candidate_resources_for(klass)
    # TODO: remove this hack order by identifier
    return klass.all if [Yunoo::Path, Yunoo::Course].include?(klass)
    
    scope = options.try(:[], :scope).try(:[], klass.to_s.underscore.to_sym)
    return scope.call if scope
    if order
      if order.is_a?(Hash)
        klass.order(order[klass.to_s.underscore.to_sym])
      else
        klass.order(order)
      end
    else
      klass.all
    end
  end
end

Administrate::Field::HasMany.class_eval do
  def candidate_resources_with_scope
    return options[:scope].call if options.key?(:scope)
    original_candidate_resources
  end

  alias_method :original_candidate_resources, :candidate_resources
  alias_method :candidate_resources, :candidate_resources_with_scope
end

Administrate::Field::Number.class_eval do
  def prefix_with_proc
    return options[:prefix].call if options[:prefix].is_a?(Proc)

    original_prefix
  end

  alias_method :original_prefix, :prefix
  alias_method :prefix, :prefix_with_proc
end
