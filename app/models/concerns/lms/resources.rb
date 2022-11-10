# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Resources
    PROCESSABLE_REMOTE_ITEMS_LIMIT = {
      skills: 400,
      groups: 400,
      courses: 1800,
      programs: 400,
      paths: 400,
      path_sessions: 800,
      sessions: 700,
      custom_fields: 200
    }.freeze

    REMOTE_RESOURCES = %w[
      paths
      path_sessions
    ].freeze
    # FIXME, you should have only one limit error and have the class as data
    class ExceededProcessableRemoteSkillsLimit < StandardError; end

    class ExceededProcessableRemoteSessionsLimit < StandardError; end

    class ExceededProcessableRemoteProgramsLimit < StandardError; end

    class ExceededProcessableRemoteGroupsLimit < StandardError; end

    class ExceededProcessableRemoteCoursesLimit < StandardError; end

    def synchronise_remote_resources_with_transaction!
      ActiveRecord::Base.transaction do
        synchronise_remote_resources!
      end
    end

    protected

    def synchronise_remote_resources!
      REMOTE_RESOURCES.each do |resource|
        puts "----------------------------------syncrhonizing #{resource}-------------------------------------------------------"
        Synchronizer.new(self, resource).synchronize!
        puts "----------------------------------finished sync #{resource}-------------------------------------------------------"
      end
    end

    class Synchronizer
      def initialize(account, resource_name)
        # model is the account
        self.account = account
        self.lms_client = account.lms_client
        self.resource_name = resource_name
      end

      def synchronize!
        puts '----------------------------------destroying removed resources from LMS locally-------------------------------------------------------'
        absent_from_lms_scope.destroy_all
        puts '----------------------------------finished destroying removed resources from LMS locally-------------------------------------------------------'
        remote_data.each do |lms_resource|
          Mobility.with_locale account.default_locale do
            create_or_update_resource(lms_resource)
          end
        end
      end

      def create_or_update_resource(lms_resource)
        resource_name
          .classify
          .constantize
          .create_or_update_from_360(
            lms_resource,
            account.id
          )
      end

      def remote_data
        return items if items

        self.items = lms_client.send("retrieve_#{plural_resource_name}")
        raise_limit_reached! if items.count > PROCESSABLE_REMOTE_ITEMS_LIMIT[resource_sym]
        items
      end

      def remote_data_ids
        binding.pry
        attr_id = plural_resource_name == 'path_sessions' ? :sessionId : :_id
        remote_data.map do |element|
          element.send(attr_id)
        end
      end

      def absent_from_lms_scope
        account.send(
          plural_resource_name
        ).where.not(
          lms_id: remote_data_ids
        )
      end

      protected

      def raise_limit_reached!
        raise(
          Account.const_get("ExceededProcessableRemote#{plural_resource_name.capitalize}Limit"),
          "#{items.count} #{plural_resource_name} received"
        )
        # SHOULD BE
        # ExceededProcessableRemoteLimit.new(plural_resource_name, count: items.count).raise
      end

      def resource_sym
        @resource_sym ||= plural_resource_name.to_sym
      end

      def plural_resource_name
        @plural_resource_name ||= resource_name.pluralize
      end

      attr_accessor :account, :resource_name, :items, :lms_client
    end
  end
end
#
# module Lms
#   # import/sync methods for groups
#   module Resources
# PROCESSABLE_REMOTE_ITEMS_LIMIT = {
#   skills: 300,
#   groups: 300,
#   courses: 600,
#   programs: 300,
#   sessions: 500
# }.freeze
#     REMOTE_RESOURCES = %w[
#       session
#       group
#       skill
#       program
#       course
#     ]
#     class ExceededProcessableRemoteSkillsLimit < StandardError; end
#
#     class ExceededProcessableRemoteSessionsLimit < StandardError; end
#
#     class ExceededProcessableRemoteProgramsLimit < StandardError; end
#
#     class ExceededProcessableRemoteGroupsLimit < StandardError; end
#
#     class ExceededProcessableRemoteCoursesLimit < StandardError; end
#
#     def sync_all_remote_resources
#       ActiveRecord::Base.transaction do
#         REMOTE_RESOURCES.each do |resource|
#           puts("--------------------- syncing #{resource} ----------------------")
#           send("sync_#{resource.pluralize}")
#           puts("--------------------- synced #{resource} ----------------------")
#         end
#       end
#     end
#
#     REMOTE_RESOURCES.each do |resource|
#       pluralized_resource = resource.pluralize
#       define_method("remote_#{pluralized_resource}") do
#         instance_variable_set(
#           "@remote_#{pluralized_resource}",
#           lms_client.send("retrieve_#{pluralized_resource}")
#         )
#         remote_resources = instance_variable_get("@remote_#{pluralized_resource}")
#         if remote_resources.count > PROCESSABLE_REMOTE_ITEMS_LIMIT[resource.pluralize.to_sym]
#           raise(
#             Account.const_get("ExceededProcessableRemote#{pluralized_resource.capitalize}Limit"),
#             "#{remote_resources.count} #{pluralized_resource} received"
#           )
#         end
#         remote_resources
#       end
#
#       define_method("remote_#{pluralized_resource}_ids") do
#         send("remote_#{pluralized_resource}").map(&:_id)
#       end
#
#       define_method("absent_#{pluralized_resource}_from_lms") do
#         send(
#           pluralized_resource
#         ).where.not(
#           lms_id: send("remote_#{pluralized_resource}_ids")
#         )
#       end
#
#       define_method("sync_#{pluralized_resource}") do
#         send("absent_#{pluralized_resource}_from_lms").destroy_all
#         send("remote_#{pluralized_resource}").each do |lms_resource|
#           Mobility.with_locale default_locale do
#             resource
#               .classify
#               .constantize
#               .create_or_update_from_360(
#                 lms_resource,
#                 id
#               )
#           end
#         end
#       end
#     end
#   end
# end
