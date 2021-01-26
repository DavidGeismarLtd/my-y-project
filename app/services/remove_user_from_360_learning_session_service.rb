class RemoveUserFrom360LearningSessionService
  class << self
    def call(program:, user:)
      lms_program_session = LMS_CLIENT.retrieve_group_program_sessions(program.group.lms_data['_id']).first
      LMS_CLIENT.remove_user_from_session(
        lms_program_session._id,
        user.learning_360_id
      )
    end
  end
end
