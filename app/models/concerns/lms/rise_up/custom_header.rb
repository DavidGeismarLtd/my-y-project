module Lms
  module RiseUp
    module CustomHeader
      extend ActiveSupport::Concern
      class_methods do
        def upsert_from_rise_up(lms_custom_header, account)
          upsert(
            {
              lms_id: lms_custom_header.id,
              lms_data: lms_custom_header,
              parent_id: fetch_parent_id(lms_custom_header),
              lms_name: lms_custom_header.link_name,
              embedded_url: lms_custom_header.link_url,
              tab_name: lms_custom_header.link_name,
              account_id: account.id
            },
            unique_by: %i[lms_id account_id]
          )
        end

        def fetch_parent_id(lms_custom_header)
          return if lms_custom_header.parent_id.nil?

          find_by(lms_id: lms_custom_header.parent_id)&.id
        end
      end
    end
  end
end
