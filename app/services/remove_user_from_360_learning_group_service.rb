class RemoveUserFrom360LearningGroupService
  class << self
    def call(program:, user:)
      LMS_CLIENT.remove_user_from_group(
        program.group.lms_data['_id'],
        user.email
      )
    end
  end
end
