
module AdministrateExportable
  class ExporterService

    def csv
      CSV.generate(headers: true) do |csv|

        csv << headers

        collection.find_each do |record|
          csv << attributes_to_export.map do |attribute_key, attribute_type|
            record_attribute(record, attribute_key, attribute_type)
          end.flatten
        end
      end
    end

    private


    def record_attribute(record, attribute_key, attribute_type)
      field = attribute_type.new(attribute_key, record.send(attribute_key), 'index', resource: record)
      transform_on_export = attribute_type.respond_to?(:options) && attribute_type.options[:transform_on_export]

      if transform_on_export.is_a? Proc
        return transform_on_export.call(field)
      end

      case field.class.to_s
      when Administrate::Field::BelongsTo.to_s, Administrate::Field::HasOne.to_s, Administrate::Field::Polymorphic.to_s
        field.display_associated_resource if field.data
      when Administrate::Field::HasMany.to_s
        field.data.count if field.data
      when Administrate::Field::DateTime.to_s
        field.datetime if field.data
      when Administrate::Field::Date.to_s
        field.date if field.data
      when Administrate::Field::Email.to_s, Administrate::Field::Select.to_s
        field.data
      when Administrate::Field::Password.to_s, Administrate::Field::String.to_s, Administrate::Field::Text.to_s
        field.truncate
      when Administrate::Field::Time.to_s
        field.data.strftime("%I:%M%p").to_s if field.data
      when ::Administrate::Field::Mobility::String.to_s, ::Administrate::Field::Mobility::Text.to_s, TrixTranslatableField.to_s
        field.data
      when PriceTiersField.to_s
        field.display_tiers
      when ::Administrate::Field::JSONB.to_s
        field.data
      when GroupedOrganizationCreditsField.to_s
        # field.data returns a hash
        field.data.map do |product, credit_count|
          if product
            "#{product.yunoo_title}: #{credit_count}"
          else
            "Universal: #{credit_count}"
          end
        end.join(', ')
      when ImprovedSelectField.to_s
        if field.attribute == :publication_status
          field.to_a
        else
          field.to_s
        end
      else
        field.to_s
      end
    end

    def headers
      results = attributes_to_export.map do |attribute_key, type|
        attr_key = attribute_key.to_s

        if type == TrixTranslatableField
          build_translatable_headers(attr_key)
        elsif type.respond_to?(:deferred_class)
          if translatable_classes.include?(type.deferred_class) || attr_key == "publication_status"
             build_translatable_headers(attr_key)
          else
            I18n.t(
              "helpers.label.#{resource_class.name.downcase}.#{attr_key}",
              default: attr_key,
            ).titleize
          end
        elsif attr_key.include?('_id')
          attr_key
        else
          I18n.t(
                  "helpers.label.#{resource_class.name.downcase}.#{attr_key}",
                  default: attr_key,
                ).titleize
        end
      end
      results.flatten.compact
    end

    def translatable_classes
      [TrixTranslatableField, Administrate::Field::Mobility::String, ::Administrate::Field::Mobility::Text]
    end

    def build_translatable_headers(attr_key)
      ::ActsAsTenant.current_tenant.languages.map do |language|
        "#{attr_key}_#{language.code}"
      end
    end
  end
end
