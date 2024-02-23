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
            create_course_skills(course) if account.moodle_competencies_activated
            create_course_categories(course)
            create_course_sections(course)
            create_authors(course)
          end

          create_tenants if account.sync_moodle_tenant

          # account.lms_client.groups.index.each do |moodle_group|
          #   ::Moodle::Group.upsert_from_moodle(moodle_group, account)
          # end
        end

        def create_authors(course)
          # Fetch enrolled users with specific roles from Moodle
          enrolled_users_in_course = fetch_enrolled_users_with_roles(course.lms_id)

          # Process each Moodle user to create or update corresponding author records
          enrolled_users_in_course.each do |moodle_user|
            process_moodle_user(moodle_user, course)
          end
        end

        def fetch_enrolled_users_with_roles(lms_id)
          enrolled_users = account.lms_client.courses.enrolled_users(lms_id)
          enrolled_users.select do |user|
            user_roles = user['roles'].map { |role| role['shortname'] }
            user_roles.include?('trainer') || user_roles.include?('editingteacher')
          end
        end

        def process_moodle_user(moodle_user, course)
          author = Author.find_or_initialize_by(email: moodle_user['email'], lms_id: moodle_user['id'],
                                                account:)
          update_author_attributes(author, moodle_user)
          attach_avatar_if_changed(author, moodle_user['profileimageurl'])
          author.save(validate: false)
          associate_author_with_course(author, course)
        end

        def update_author_attributes(author, moodle_user)
          author.email = moodle_user['email']
          author.lms_data = moodle_user
          author.first_name = moodle_user['firstname']
          author.last_name = moodle_user['lastname']
          author.bio = moodle_user['description']
          author.headline = moodle_user['institution']
          author.account = account
        end

        def associate_author_with_course(author, course)
          # Checks if the author is already associated with the course
          return if course.authors.include?(author)

          course.authors << author
        end

        def attach_avatar_if_changed(author, avatar_url)
          return unless avatar_url.present?

          require 'open-uri'
          # Checks if the avatar needs to be updated
          return unless author.avatar.attached? == false || author.avatar.blob.url != avatar_url

          avatar = URI.open(avatar_url) # Handle exceptions in production
          author.avatar.attach(io: avatar, filename: "avatar_#{author.email}.jpg")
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

          account.update(moodle_competencies_activated: false)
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
