class Collaborator
  class Import
    include ActiveModel::Model
    attr_accessor :import_job_id

    def save
      process!
      errors.none?
    end

    def process!
      @imported_count = 0
      CSV.parse(csv_uri, headers: true, header_converters: :symbol, col_sep: ';', liberal_parsing: true) do |_row|
        add_collaborator_to_organization!
        @imported_count += 1
      rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid, ExistingCollabatorError,
             Learning360::ApiResponseError => e
        handle_error(e)
      end
    end

    def add_collaborator_to_organization!
      Organizations::CreateCollaboratorService.call(
        organization,
        row.to_h.except!(nil, :role)
      )
    end

    def csv_uri
      URI.parse(import_job.csv_file.url).read
    end

    def import_job
      @import_job ||= ImportJob.find(import_job_id)
    end

    def handle_error(error)
      case error.class.to_s
      when 'Collaborator::Import::ExistingCollabatorError'
        errors.add(:base, "Line #{$.} - #{error.message}")
      when 'Learning360::ApiResponseError'
        errors.add(:base, "Line #{$.} - #{error.message}")
      when 'ActiveRecord::RecordInvalid'
        errors.add(:base, "Line #{$.} - #{error.message}")
      end
    end

    def organization
      @organization ||= Organization.find(organization_id)
    end
  end
end
