module Moodle
  class UpsertCourseService < ApplicationService
    attr_accessor :moodle_course, :account

    def initialize(moodle_course, account)
      self.moodle_course = moodle_course
      self.account = account
    end

    def call
      ActiveRecord::Base.transaction do
        course = ::Moodle::Course.upsert_from_moodle(moodle_course, account)
        create_course_skills(course) if account.moodle_competencies_activated
        create_course_categories(course)
        create_course_sections(course)
        create_authors(course)
      end
    end

    def create_authors(course)
      # Fetch enrolled users with specific roles from Moodle (trainers)
      trainers = fetch_enrolled_users_with_trainer_role(course.lms_id)

      remove_trainers_not_in_course(course, trainers)
      # Process each Moodle user to create or update corresponding author records
      trainers.each do |moodle_user|
        process_moodle_user(moodle_user, course)
      end
    end

    def remove_trainers_not_in_course(course, trainers)
      course.authors.each do |author|
        # Check if the trainer is still enrolled in the course
        next if trainers.any? { |trainer| trainer['id'].to_s == author.lms_id }

        # Remove the trainer from the course
        course.authors.delete(author)
      end
    end

    # fetch the trainers from the course
    def fetch_enrolled_users_with_trainer_role(lms_id)
      enrolled_users = account.lms_client.courses.enrolled_users(lms_id)
      enrolled_users.select do |user|
        user_roles = user['roles'].map { |role| role['shortname'] }
        user_roles.include?('trainer')
      end
    end

    def process_moodle_user(moodle_user, course)
      author = Author.find_or_initialize_by(email: moodle_user['email'], lms_id: moodle_user['id'],
                                            account:)
      update_author_attributes(author, moodle_user)
      # attach_avatar_if_changed(author, moodle_user['profileimageurl'])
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

    def create_course_sections(course)
      account.lms_client.courses.contents(course.lms_id).each_with_index do |moodle_section, index|
        ::Moodle::Section.upsert_from_moodle(moodle_section, course, index)
        # need to change the relationship between section and module (many to many)
        # moodle_section['modules'].each do |lms_module|
        #   ::Moodle::Module.upsert_from_moodle(lms_module, section, index)
        # end
      end
    end
  end
end
