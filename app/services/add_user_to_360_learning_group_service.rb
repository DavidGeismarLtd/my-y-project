class AddUserTo360LearningGroupService
  class << self
    def call(program:, user:)
      current_tenant.lms_client.add_user_to_group(
        program.group.lms_data['_id'],
        user.lms_email
      )
    end
  end
end
