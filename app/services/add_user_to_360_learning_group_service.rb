class AddUserTo360LearningGroupService
  class << self
    def call(program:, user:)
      LMS_CLIENT.add_user_to_group(
        program.group.lms_data['_id'],
        user.email
      )
    end
  end
end
