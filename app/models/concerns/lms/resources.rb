# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Resources
    PROCESSABLE_REMOTE_ITEMS_LIMIT = {
      skills: 300,
      groups: 300,
      courses: 600,
      programs: 300,
      sessions: 500
    }.freeze
    REMOTE_RESOURCES = %w[
      session
      group
      skill
      program
      course
    ]
    class ExceededProcessableRemoteSkillsLimit < StandardError; end

    class ExceededProcessableRemoteSessionsLimit < StandardError; end

    class ExceededProcessableRemoteProgramsLimit < StandardError; end

    class ExceededProcessableRemoteGroupsLimit < StandardError; end

    class ExceededProcessableRemoteCoursesLimit < StandardError; end

    def sync_all_remote_resources
      ActiveRecord::Base.transaction do
        REMOTE_RESOURCES.each do |resource|
          puts("--------------------- syncing #{resource} ----------------------")
          send("sync_#{resource.pluralize}")
          puts("--------------------- synced #{resource} ----------------------")
        end
      end
    end

    REMOTE_RESOURCES.each do |resource|
      pluralized_resource = resource.pluralize
      define_method("remote_#{pluralized_resource}") do
        instance_variable_set(
          "@remote_#{pluralized_resource}",
          lms_client.send("retrieve_#{pluralized_resource}")
        )
        remote_resources = instance_variable_get("@remote_#{pluralized_resource}")
        if remote_resources.count > PROCESSABLE_REMOTE_ITEMS_LIMIT[resource.pluralize.to_sym]
          raise(
            Account.const_get("ExceededProcessableRemote#{pluralized_resource.capitalize}Limit"),
            "#{remote_resources.count} #{pluralized_resource} received"
          )
        end
        remote_resources
      end

      define_method("remote_#{pluralized_resource}_ids") do
        send("remote_#{pluralized_resource}").map(&:_id)
      end

      define_method("absent_#{pluralized_resource}_from_lms") do
        send(
          pluralized_resource
        ).where.not(
          lms_id: send("remote_#{pluralized_resource}_ids")
        )
      end

      define_method("sync_#{pluralized_resource}") do
        send("absent_#{pluralized_resource}_from_lms").destroy_all
        send("remote_#{pluralized_resource}").each do |lms_resource|
          Mobility.with_locale default_locale do
            resource
              .classify
              .constantize
              .create_or_update_from_360(
                lms_resource,
                id
              )
          end
        end
      end
    end
  end
end
