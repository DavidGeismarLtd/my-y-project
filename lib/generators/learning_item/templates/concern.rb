module Lms
  module <%= @lms_name.classify %>
    module <%= name.classify %>
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_<%= @lms_name.underscore %>(lms_<%= name.underscore %>)
          base_attributes = {
            lms_data: lms_<%= name.underscore %>,
            lms_id: lms_<%= name.underscore %>.id,
            lms_name: lms_<%= name.underscore %>.name,
            account_id: <%= name.underscore %>.account.id
          }
          existing_<%= name.underscore %> = find_by(lms_id: lms_<%= name.underscore %>.id.to_s)
          if existing_<%= name.underscore %>
            existing_<%= name.underscore %>.update!(base_attributes)
          else
            create(base_attributes)
          end
        end
      end
    end
  end
end
