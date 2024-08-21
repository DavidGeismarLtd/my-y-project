module <%= @lms_name.classify %>
  class Products<%= name.classify %> < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :<%= @lms_name %>_<%= name %>, class_name: '<%= @lms_name.classify %>::<%= name.classify %>'
  end
end
