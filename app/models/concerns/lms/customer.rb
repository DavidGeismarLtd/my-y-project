module Lms
  # 360Learning api utilities
  module Customer
    def create_or_invite_customer_params(user_locale = nil, groups = [])
      base = {
        mail: lms_email,
        firstName: first_name,
        lastName: last_name,
        sendCredentials: 'true',
        lang: user_locale || account.default_locale || 'fr',
        groups: group_items_params(groups)
      }
    end

    # upon creation of user on 360 we can directly add him to the groups he's supposed to be part of
    def group_items_params(groups)
      groups.each_with_object({}).with_index do |(group, hash), index|
        index += 1
        hash[index.to_s] = group._id
      end
    end
  end
end
