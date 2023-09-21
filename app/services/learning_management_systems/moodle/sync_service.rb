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

        def synchronize!
          account.lms_client.courses.index.each do |moodle_course|
            ::Moodle::Course.create(
              lms_data: moodle_course,
              lms_id: moodle_course['id'],
              lms_name: moodle_course['displayname'],
              yunoo_title: moodle_course['displayname'],
              start_date: moodle_course['startdate'],
              end_date: moodle_course['enddate'],
              account:
            )
          end
        end

        def create_course_modules(course_id)
          account.lms_client.content(course_id).each do |moodle_section|
            Moodle::Section.create(
              name: moodle_section['name'],
              lms_id: moodle_section['id'],
              lms_data: moodle_section
            )
          end
        end

        def create_course_skills(_course)
          account.lms_client.competencies.list_course_competencies(moodle_course['id']).each do |moodle_competency|
            # Skill.create(
            #   lms_data: moodle_competency,
            #   lms_source: 'moodle',
            #   lms_name: moodle_competency['name'],
            #   lms_id: moodle_competency['id'],
            #   account: account
            # )
            # Todo we should create a skilllearningitem too
          end
        end

        def create_course_categories(course)
          # weird a course can only be in one category ?
          lms_category = account.lms_client.categories.show(course['categoryid'])
          Category.create(
            lms_data: lms_category,
            lms_source: 'moodle',
            lms_name: lms_category['name'],
            lms_id: lms_category['id'],
            account:
          )
        end

        attr_accessor :account
      end
    end
  end
end
