module Lms
  module Moodle
    module Group
      extend ActiveSupport::Concern
      class_methods do
        # check if this could be replace by upsert method like in rise_up/training concern
        def upsert_from_moodle(lms_group)
          base_attributes = {
            lms_data: lms_group,
            lms_id: lms_group.id,
            lms_name: lms_group.name,
            account_id: group.account.id
          }
          existing_group = find_by(lms_id: lms_group.id.to_s)
          if existing_group
            existing_group.update!(base_attributes)
          else
            create(base_attributes)
          end
        end
      end
    end
  end
end
