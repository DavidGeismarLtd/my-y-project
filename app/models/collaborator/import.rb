class Collaborator::Import
  class ExistingCollabatorError < StandardError; end
  include ActiveModel::Model
  attr_accessor :file, :imported_count, :organization_id

  def save
    process!
    binding.pry
    errors.none?
  end

  def process!
    @imported_count = 0
    CSV.foreach(file.path, headers: true, header_converters: :symbol, col_sep: ';') do |row|
      row = row.to_h
      row.delete(nil)
      begin
        raise ExistingCollabatorError, row[:email] if Collaborator.find_by_email(row[:email])

        @collaborator = Collaborator.new(
          email: row[:email],
          lms_email: row[:email],
          password: row[:password] || 'default_collaborator',
          first_name: row[:first_name],
          last_name: row[:last_name],
          organization_id: organization_id
        )
        ActiveRecord::Base.transaction do
          @collaborator.save!
          @collaborator.find_or_create_on_360(
            user_params_on_lms(row)
          )
        end
        @imported_count += 1
      rescue ExistingCollabatorError, Learning360::ApiResponseError => e
        handle_error(e)
      end
    end
  end

  def handle_error(error)
    case error.class.to_s
    when 'Collaborator::Import::ExistingCollabatorError'
      binding.pry
      errors.add(:base, "Line #{$.} - #{error.message}")
    when 'Learning360::ApiResponseError'
      errors.add(:base, "Line #{$.} - #{error.message}")
    when 'ActiveRecord::RecordInvalid'
      errors.add(:base, "Line #{$.} - #{@collaborator.errors.full_messages.join(',')}")
    end
  end

  def user_params_on_lms
    autorized_row = extract_authorized_params(row)

    return autorized_row unless autorized_row[:group_id].present?

    row.merge!(
      groups: {
        '0' => autorized_row[:group_id]
      }
    )
  end

  def extract_authorized_params(row)
    row.except(
      :role,
      :label
    )
  end
end
