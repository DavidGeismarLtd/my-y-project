module <%= @lms_name.classify %>
  class <%= name.classify %> < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::<%= @lms_name.classify %>::<%= name.classify %>
    
    # associations
  end
end