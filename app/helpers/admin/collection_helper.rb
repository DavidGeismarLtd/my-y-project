module Admin
    module CollectionHelper
        def get_order_status(collection_presenter, attr_name, params)
            active_order = params[collection_presenter.resource_name].try(:[], :order)&.to_sym == attr_name
            order_klass = active_order ? 'text-riseup-primary' : 'text-riseup-light-gray'
            
            [active_order, order_klass]
        end
    end
end