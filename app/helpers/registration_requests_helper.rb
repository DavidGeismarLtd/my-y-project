# app/helpers/registration_requests_helper.rb
module RegistrationRequestsHelper
  def render_form(form_config, form_object)
    if form_config.has_key?('action') && form_config.has_key?('method')
      form_with(model: form_object, url: form_config['action'], method: form_config['method']) do |form|
        render_steps(form, form_config)
      end
    elsif form_object
      form_with(model: form_object) do |form|
        render_steps(form, form_config)
      end
    else
      content_tag :div, class: 'steps-container' do
        render_steps(nil, form_config)
      end
    end
  end

  def extract_validations(config, object_name = nil)
    validations = {}
    config['steps'].each do |step|
      step['sections'].each do |section|
        section['fields']&.each do |field|
          field_name = "data[#{field['name']}]"
          field_name = "#{object_name}[#{field_name}]" if object_name

          validations[field_name] = field['validations'] if field['validations']
        end
      end
    end
    validations
  end

  private

  def render_steps(form, form_config)
    # Iterate over the steps and render each step
    form_config['steps'].each_with_index do |step_config, index|
      # Render each step, pass the form object if available
      concat(render_step(form, step_config, index, form_config['steps'].length))
    end
  end

  def render_form_field(form, field_config)
    field_config.with_indifferent_access
    label_text = field_config['label'][I18n.locale.to_s] # Adjust for localization
    field_name = "data[#{field_config['name']}]"
    default_value = field_config['default'] || user_value(field_config['name'])
    required = field_config['required'] == true
    css_class = 'mt-2 block w-full rounded-md border-0 py-1.5 text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 placeholder:text-gray-400 focus:ring-2 focus:ring-inset focus:ring-indigo-600 sm:text-sm sm:leading-6'

    content_tag(:div, class: 'sm:col-span-3') do
      form.label(field_name, label_text, class: 'block text-sm font-medium leading-6 text-gray-900') +
        case field_config['type']
        when 'text', 'email', 'tel', 'password', 'url', 'number', 'search'
          form.text_field(field_name, value: default_value, class: css_class, required:)
        when 'textarea'
          form.text_area(field_name, value: default_value, class: css_class, required:)
        when 'select'
          form.select(field_name, options_for_select(field_config['options'], default_value), {}, class: css_class,
                                                                                                  required:)
        when 'checkbox'
          form.check_box(field_name, { class: css_class, checked: default_value })
        when 'radio'
          field_config['options'].map do |option|
            form.radio_button(field_name, option, class: css_class, checked: (option == default_value)) +
              form.label("#{field_name}_#{option}", option, class: 'block text-sm font-medium leading-6 text-gray-900')
          end.join.html_safe
        when 'date', 'datetime', 'datetime-local'
          form.date_field(field_name, value: default_value, class: css_class, required:)
        when 'file'
          form.file_field(field_name, class: css_class, required:)
        when 'range'
          form.range_field(field_name, value: default_value, class: css_class, required:)
        when 'color'
          form.color_field(field_name, value: default_value, class: css_class, required:)
        else
          'Unknown field type'
        end
    end
  end

  def user_value(field_name)
    current_user.send(field_name) if current_user.respond_to?(field_name)
  end
end
