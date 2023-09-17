require 'liquid'

module MaglevLegacySiteImporter
  class LegacyPagesDrop < ::Liquid::Drop
    def initialize(account)
      @account = account
    end

    def liquid_method_missing(name)
      page = @account.pages.find_by(name: name)
      LegacyPageEditableFields.new(page)
    end
  end

  class LegacyPageEditableFields < ::Liquid::Drop
    def initialize(page)
      @page = page
    end

    def liquid_method_missing(label)
      field = @page.editable_fields.find_by(label: label)
      field.value(locale: Maglev::I18n.current_locale).strip
    end
  end
end
