# frozen_string_literal: true

class LearningService
  def client
    @client ||= Learning360::Client.new ENV['LEARNING_API_KEY'], ENV['LEARNING_COMPANY_ID']
  end

  def sync_360_zedental
    Rails.logger.info 'Starting sync 360 --> Zedental'
    lms_programs = client.get_templates
    lms_programs.each do |lms_program|
      create_or_update_zedental_program(lms_program)
    end
    Rails.logger.info 'Finished sync 360 --> Zedental'
  end

  private

  # POSSIBILITY TO GET SKILLS FOR PROGRAM BUT DONT SEE THE UTILITY FOR NOW
  def create_or_update_zedental_program(lms_program)
    existing_program = zedental_program(lms_program)
    if existing_program
      update_existing_program(existing_program, lms_program)
    else
      create_program(lms_program)
    end
  end

  def update_existing_program(existing_program, lms_program)
    if existing_program.update_attribute('lms_data', lms_program)
      Rails.logger.info "Update program #{lms_program['name']}"
    else
      Rails.logger.info "An error occured while trying to update program #{lms_program['name']}"
    end
  end

  def create_program(lms_program)
    program = Program.new(
      title: lms_program['name'],
      lms_data: lms_program,
      author_id: get_or_create_author(lms_program['author']).id
    )
    if program.save(validate: false)
      Rails.logger.info "Imported program #{lms_program['name']}"
    else
      Rails.logger.info "An error occured importing program #{lms_program['name']}"
    end
  end

  def get_or_create_author(lms_program_author)
    author = Author.find_by_email(lms_program_author)
    return author if author

    author = Author.new(email: lms_program_author)
    author if author.save(validate: false)
  end

  def zedental_program(lms_program)
    Program.where('lms_data @> ?', { _id: lms_program['_id'] }.to_json).first
  end
end
