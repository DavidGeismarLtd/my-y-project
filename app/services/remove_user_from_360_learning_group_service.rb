class RemoveUserFrom360LearningGroupService
  class << self
    def call(program:, user:)
      current_tenant.lms_client.remove_user_from_group(
        program.group.lms_data['_id'],
        user.lms_email
      )
    end
  end
end
