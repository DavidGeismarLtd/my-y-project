# frozen_string_literal: true

class Group < ApplicationRecord
  has_one :program

  def self.import_from_360(client)
    client.get_groups
  end

  def self.create_or_update_from_360(lms_group, lms_client)
    program = Program.find_by_lms_group_id(lms_group['_id'], lms_client)
    return unless program

    program.group = find_by_lms_id_and_upsert(
      lms_group['_id'],
      lms_data: lms_group,
      program_id: program.id
    )
    program.save!(context: :import)
  end

  def self.find_by_lms_id_and_upsert(lms_id, attributes = {})
    group = find_by_lms_id(lms_id)
    return create!(attributes) unless group

    group.tap do |g|
      g.update!(attributes)
    end
  end

  def self.find_by_lms_id(lms_group_id)
    where(
      'lms_data @> ?',
      { _id: lms_group_id }.to_json
    ).first
  end
end
