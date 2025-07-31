module Organizations
  class CsvCollaboratorsImportJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(import_job_id, organization_id)
      Rails.logger.info "Starting CSV Collaborators Import Job for ImportJob ID: #{import_job_id}, Organization ID: #{organization_id}"
      @import_collaborators = Collaborator::Import.new(
        import_job_id: import_job_id,
        organization_id: organization_id
      )
      @import_collaborators.save
    end
  end
end
