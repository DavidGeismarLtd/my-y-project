module Lms
  # 360Learning api utilities
  module Collaborator
    def collaborator_params
      {
        mail: email,
        password: lms_data['password'],
        firstName: first_name,
        lastName: last_name,
        phone: lms_data['phone'],
        lang: lms_data['language'] || lms_data['lang'],
        job: lms_data['job'] || lms_data['title'],
        organization: lms_data['organization'],
        custom: lms_data['additional_information']
        # check how to handle
        # labels: lms_data
        # groups: lms_data
      }
    end
  end
end
