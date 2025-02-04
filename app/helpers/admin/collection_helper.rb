module Admin
    module CollectionHelper
        def sort_icon_status(collection_presenter, attr_name, params)
            active_order = params[collection_presenter.resource_name].try(:[], :order)&.to_sym == attr_name
            order_klass = active_order ? 'text-riseup-primary' : 'text-riseup-light-gray'
            
            icon_direction = if active_order && params[collection_presenter.resource_name].try(:[], :direction) == 'desc'
              'down'
            else
              'up'
            end
        
            content_tag(:i, nil, class: "text-xs fas fa-arrow-#{icon_direction} #{order_klass}")
        end
    end
end