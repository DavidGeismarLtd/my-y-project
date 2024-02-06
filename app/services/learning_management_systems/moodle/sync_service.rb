# frozen_string_literal: true

module LearningManagementSystems
  module Moodle
    # import/sync methods for groups
    class SyncService < ApplicationService
      attr_accessor :account

      def initialize(account:)
        self.account = account
      end

      def call
        MoodleSynchronizer.new(account).synchronize!
      end

      class MoodleSynchronizer
        def initialize(account)
          # model is the account
          self.account = account
        end

        # tool_tenant_get_tenants
        # tool_tenant_allocate_user
        def synchronize!
          account.lms_client.courses.index.each do |moodle_course|
            course = ::Moodle::Course.upsert_from_moodle(moodle_course, account)
            create_course_skills(course)
            create_course_categories(course)
            create_course_sections(course)
          end

          create_tenants if account.sync_moodle_tenant

          # account.lms_client.groups.index.each do |moodle_group|
          #   ::Moodle::Group.upsert_from_moodle(moodle_group, account)
          # end
        end

        def create_tenants
          account.lms_client.tenants.index.each do |moodle_tenant|
            ::Moodle::Tenant.upsert_from_moodle(moodle_tenant, account)
          end
        end

        def create_course_sections(course)
          account.lms_client.courses.contents(course.lms_id).each_with_index do |moodle_section, index|
            ::Moodle::Section.upsert_from_moodle(moodle_section, course, index)
            # need to change the relationship between section and module (many to many)
            # moodle_section['modules'].each do |lms_module|
            #   ::Moodle::Module.upsert_from_moodle(lms_module, section, index)
            # end
          end
        end

        def create_course_skills(course)
          account.lms_client.competencies.list_course_competencies(course.lms_id).each do |moodle_competency|
            create_skill(moodle_competency['competency'], course, account)
          end
        rescue MoodleRb::MoodleError => e
          raise e unless e.message == 'Les compétences ne sont pas activées.'

          Rails.logger.info 'Competencies are not activated on this Moodle instance'
        end

        def create_skill(moodle_competency, course, account)
          skill = ::Skill.upsert_from_moodle(moodle_competency, account)
          ::LearningItemsSkill.create(
            skill:,
            learning_item: course
          )
        end

        def create_course_categories(course)
          # weird a course can only be in one category ?
          return unless course.lms_data['categoryid']

          lms_category = account.lms_client.categories.show(course.lms_data['categoryid'])
          return unless lms_category

          Category.upsert_from_moodle(lms_category, account)
        end

        attr_accessor :account
      end
    end
  end
end
