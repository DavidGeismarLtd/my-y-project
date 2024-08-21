module <%= @lms_name.classify %>
  class <%= name.classify %> < ApplicationRecord
    include Lms::LearningItemSupport
    include Lms::<%= @lms_name.classify %>::<%= name.classify %>
    include SessionSupport
    belongs_to :<%= options[:belongs_to].underscore %>

    has_many :<%= @lms_name.underscore %>_products_<%= name.underscore.pluralize %>, class_name: '<%= @lms_name.classify %>::Products<%= name.classify %>'


    def self.table_name_prefix
      '<%= @lms_name %>_'
    end

    def sessionable
      program
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end