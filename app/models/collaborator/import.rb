class Collaborator::Import
  include ActiveModel::Model
  attr_accessor :file, :imported_count, :organization_id

  def save
    process!
    errors.none?
  end

  def process!
    # # binding.pry
    # data = ::Roo::Spreadsheet.open(file.path) # open spreadsheet
    # headers = data.row(9)
    # @imported_count = 0
    # binding.pry
    # data.each_with_index do |row, idx|
    #   next if idx == 0 # skip header
    #
    #   user_data = [headers, row].transpose.to_h
    #   employee = Collaborator.assign_from_row(user_data.merge(organization_id: organization_id))
    #   if employee.save
    #     @imported_count += 1
    #   else
    #     errors.add(:base, "Line #{$.} - #{employee.errors.full_messages.join(',')}")
    #   end
    # end

    @imported_count = 0
    CSV.foreach(file.path, headers: true, header_converters: :symbol, col_sep: ';') do |row|
      employee = Collaborator.assign_from_row(row.to_h.merge(organization_id: organization_id))
      if employee.save
        @imported_count += 1
      else
        errors.add(:base, "Line #{$.} - #{employee.errors.full_messages.join(',')}")
      end
    end
  end
end
