module Lms
  module Moodle
    module Tenant
      extend ActiveSupport::Concern
      class_methods do
        # check if this could be replace by upsert method like in rise_up/training concern
        def upsert_from_moodle(lms_tenant, account)
          base_attributes = {
            lms_data: lms_tenant,
            lms_id: lms_tenant['id'],
            lms_name: lms_tenant['name'],
            account_id: account.id
          }

          # Find the existing tenant or initialize a new one
          tenant = find_by(lms_id: lms_tenant['id'].to_s) || new

          # Update or assign the attributes
          tenant.assign_attributes(base_attributes)

          # Save the tenant, using save! to ensure exceptions are raised for invalid records
          tenant.save!

          # Return the tenant instance
          tenant
        end
      end
    end
  end
end
