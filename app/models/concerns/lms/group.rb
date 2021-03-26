# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Group
    extend ActiveSupport::Concern
    class_methods do
      def import_from_360
        ActsAsTenant
          .current_tenant
          .lms_client
          .groups
      end

      def create_or_update_from_360(lms_group)
        program = ::Program.find_by_lms_group_id(lms_group._id)
        return unless program

        program.group = find_by_lms_id_and_upsert(
          lms_group._id,
          lms_data: lms_group
        )
        program.save!(context: :import)
      end

      def find_by_lms_id_and_upsert(lms_id, attributes = {})
        group = find_by_lms_id(lms_id)
        return create!(attributes) unless group

        group.update!(attributes)
        group
      end

      def find_by_lms_id(lms_group_id)
        where(
          'lms_data @> ?',
          { _id: lms_group_id }.to_json
        ).first
      end
    end
  end
end
