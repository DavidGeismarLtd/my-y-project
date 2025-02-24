module HeaderHelper
    def search_icon_right_margin_classes
        current_tenant.multicurrency? && current_tenant.currencies.length > 1 || current_tenant.multilingual? && current_tenant.languages.length > 1 ? 'mr-2 lg:mr-6' : 'mr-2 lg:mr-0'
    end
end