# app/helpers/custom_fields_helper.rb
module CustomFieldsHelper
  # Renders a single input for a CFV based on its definition
  def render_custom_field_input(b)
    cfv = b.object
    cfd = cfv.custom_field_definition

        # Build i18n keys: "<account>.custom_fields.<field_key>.(label|placeholder)"
    acct_key  = (current_tenant.name || "default").to_s.parameterize.underscore
    field_key = cfd.name.to_s.parameterize.underscore
    i18n_base = "#{acct_key}.custom_fields.#{field_key}"

    label_text   = I18n.t("#{i18n_base}.label",       default: cfd.name.to_s.humanize)
    placeholder  = I18n.t("#{i18n_base}.placeholder", default: nil)

    label = content_tag(:div, class: "field-unit__label") do
      b.label :value, label_text
    end

    # Common input options (apply placeholder when it exists)
    opts = { class: "w-full" }
    opts[:placeholder] = placeholder if placeholder.present?
    opts[:required] = true if cfd.required? && cfd.field_type != "boolean"

    
    input_tag =
    case cfd.field_type
    when "string"   then b.text_field   :value, **opts
    when "text"     then b.text_area    :value, **opts.merge(rows: 4)
    when "integer"  then b.number_field :value, **opts.merge(step: 1)
    when "float"    then b.number_field :value, **opts.merge(step: "any")
    when "boolean"  then b.check_box    :value # placeholder doesn't apply to checkboxes
    when "date"     then b.date_field   :value, **opts
    when "datetime" then b.datetime_local_field :value, **opts
    else                  b.text_field  :value, **opts
    end

    field = content_tag(:div, input_tag, class: "mt-1 field-unit__field")
    hidden = b.hidden_field(:custom_field_definition_id)
    content_tag(:div, safe_join([label, field, hidden]), class: "field-unit mb-4")
  end
end