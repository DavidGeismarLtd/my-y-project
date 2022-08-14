namespace :lms_resources do
  desc 'Remove duplicates'
  task remove_duplicates: :environment do
    %w[
      session
      group
      skill
      program
      course
    ].each do |lms_resource_type|
      resource_klass = lms_resource_type.classify.constantize
      resource_klass.find_each do |resource|
        duplicates = resource_klass.where(
          'lms_data @> ?',
          { _id: resource._id }.to_json
        )
        if duplicates.count > 1
          oldest_record = duplicates.order(:created_at).first
          duplicates.where.not(id: oldest_record.id).destroy_all
        end
      end
    end
  end

  task update_nil_lms_ids: :environment do
    %w[
      session
      group
      skill
      program
      course
    ].each do |lms_resource_type|
      resource_klass = lms_resource_type.classify.constantize
      resource_klass.where(lms_id: nil).find_each do |resource|
        resource.lms_id = resource.lms_data['_id']
        resource.save(validate: false)
      end
    end
  end
end
