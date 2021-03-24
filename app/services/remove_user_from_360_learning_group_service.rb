class RemoveUserFrom360LearningGroupService
  class << self
    def call(program:, user:)
      current_tenant.lms_client.remove_user_from_group(
        program.group.lms_data['_id'],
        user.email
      )
    end
  end
end
