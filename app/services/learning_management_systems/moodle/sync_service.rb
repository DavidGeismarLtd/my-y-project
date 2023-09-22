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
            course = ::Moodle::Course.create(
              lms_data: moodle_course,
              lms_id: moodle_course['id'],
              lms_name: moodle_course['displayname'],
              yunoo_title: moodle_course['displayname'],
              start_date: moodle_course['startdate'],
              end_date: moodle_course['enddate'],
              account:
            )
            create_course_skills(course)
            create_course_categories(course)
            create_course_sections(course)
          end
        end

        def create_course_sections(course)
          binding.pry
          account.lms_client.courses.contents(course.lms_id).each do |moodle_section|
            ::Moodle::Section.create(
              lms_name: moodle_section['name'],
              lms_id: moodle_section['id'],
              lms_data: moodle_section,
              course:
            )
          end
        end

        def create_course_skills(course)
          binding.pry
          account.lms_client.competencies.list_course_competencies(course.lms_id).each do |moodle_competency|
            skill = find_or_create_moodle_skill(moodle_competency)
            SkillLearningItem.create(
              skill:,
              learning_item: course
            )
          end
        end

        def find_or_create_skill(moodle_competency)
          Skill.find_or_create_by(lms_id: moodle_competency['id']) do |skill|
            skill.lms_data = moodle_competency
            skill.lms_source = 'moodle'
            skill.lms_name = moodle_competency['name']
            skill.account = account
          end
        end

        def create_course_categories(course)
          binding.pry
          # weird a course can only be in one category ?
          lms_category = account.lms_client.categories.show(course.lms_data['categoryid'])
          return unless lms_category

          Category.upsert_from_moodle(lms_category, account)
        end

        attr_accessor :account
      end
    end
  end
end
