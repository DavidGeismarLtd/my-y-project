module <%= @lms_name.classify %>
  class <%= name.classify %> < ApplicationRecord
    include Lms::<%= @lms_name.classify %>::<%= name.classify %>
    include Lms::ModuleSupport
    belongs_to :<%= options[:belongs_to].underscore %>, foreign_key: '<%= options[:belongs_to].underscore %>_id', class_name: '<%= @lms_name.classify %>::<%= options[:belongs_to].classify %>'


    def self.table_name_prefix
      '<%= @lms_name.underscore %>_'
    end
  end
end