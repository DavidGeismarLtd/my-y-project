class RemoveUserFrom360LearningSessionService
  class << self
    def call(program:, user:)
      lms_client = user.account.lms_client
      lms_program_session = lms_client.retrieve_group_program_sessions(program.group.lms_data['_id']).first
      lms_client.remove_user_from_session(
        lms_program_session._id,
        user.learning_360_id
      )
    end
  end
end
