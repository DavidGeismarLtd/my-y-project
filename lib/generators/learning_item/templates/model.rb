module <%= @lms_name.classify %>
  class <%= name.classify %> < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::<%= @lms_name.classify %>::<%= name.classify %>
    
    # associations

    def self.table_name_prefix
      '<%= @lms_name %>_'
    end
  end
end