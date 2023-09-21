module Lms
  module <%= @lms_name.classify %>
    module <%= name.classify %>
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_<%= @lms_name.underscore %>(lms_<%= name.underscore %>, <%= options[:belongs_to].underscore %>)
          base_attributes = {
            lms_data: lms_<%= name.underscore %>,
            lms_id: lms_<%= name.underscore %>.id,
            lms_name: lms_<%= name.underscore %>.name,
            account_id: <%= options[:belongs_to].underscore %>.account.id,
            <%= options[:belongs_to].underscore %>_id: <%= options[:belongs_to].underscore %>.id,
            order: lms_<%= name.underscore %>.position
          }
          existing_<%= name.underscore %> = find_by(lms_id: lms_<%= name.underscore %>.id.to_s, <%= options[:belongs_to].underscore %>_id: <%= options[:belongs_to].underscore %>.id)
          if existing_<%= name.underscore %>
            existing_<%= name.underscore %>.update!(base_attributes)
          else
            create(base_attributes.merge(<%= @lms_name.underscore %>_<%= name.underscore %>_translatable_attributes(lms_<%= name.underscore %>, <%= options[:belongs_to].underscore %>.account)))
          end
        end

        # we initialize each language with what's sent from LMS
        def <%= @lms_name.underscore %>_<%= name.underscore %>_translatable_attributes(lms_<%= name.underscore %>, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            # your attributes here
          end
        end
      end
    end
  end
end
