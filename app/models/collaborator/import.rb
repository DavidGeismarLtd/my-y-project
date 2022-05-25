class Collaborator::Import
  include ActiveModel::Model
  attr_accessor :file, :imported_count, :organization_id

  def save
    process!
    errors.none?
  end

  def process!
    @imported_count = 0
    CSV.foreach(file.path, headers: true, header_converters: :symbol, col_sep: ';') do |row|
      row = row.to_h
      row.delete(nil)
      begin
        next if Collaborator.find_by_email(row[:email])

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
          @collaborator.find_or_create_on_360(row)
        end
        @imported_count += 1
      rescue Learning360::ApiResponseError => e
        if e.is_a?(Learning360::ApiResponseError)
          errors.add(:base, "Line #{$.} - #{e.message}")
        else
          errors.add(:base, "Line #{$.} - #{@collaborator.errors.full_messages.join(',')}")
        end
      end
    end
  end
end
