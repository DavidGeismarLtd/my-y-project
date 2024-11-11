# Place this code in a initializer. E.g: config/initializers/field_error.rb
# check how we could include mobility fields here
ActionView::Base.field_error_proc = Proc.new do |html_tag, instance_tag|
  fragment = Nokogiri::HTML.fragment(html_tag)
  field = fragment.at('input,select,textarea')

  html = if field
            error_message = if instance_tag.error_message.first.is_a?(Hash)
              instance_tag.error_message.first[:one] || instance_tag.error_message.first[:other]
            else
              instance_tag.error_message.join(', ')
            end
           field['class'] = "#{field['class']} border-red-600 border focus:outline-none"
           html = <<-HTML
              #{fragment.to_s}
              <p class="mt-1 text-xs text-red-500 error-message">#{error_message.upcase_first}</p>
           HTML
           html
         else
           html_tag
         end
  html.html_safe
end
