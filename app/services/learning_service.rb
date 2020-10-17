
class LearningService
  def client
    @client ||= Learning360::Client.new ENV["LEARNING_API_KEY"], ENV["LEARNING_COMPANY_ID"]
  end

  def sync_360_zedental
    lms_programs = client.get_templates
    lms_programs.each do |lms_program|
      create_or_update_zedental_program(lms_program)
    end
  end

  private

  # POSSIBILITY TO GET SKILLS FOR PROGRAM BUT DONT SEE THE UTILITY FOR NOW
  def create_or_update_zedental_program(lms_program)
    existing_program = zedental_program(lms_program)
    if existing_program
      existing_program.update(lms_data: lms_program)
    else
      program = Program.new(
        title: lms_program['name'],
        lms_data: lms_program,
        author_id: get_or_create_author(lms_program['author']).id
      )
      program.save(validate: false)
    end
  end

  def get_or_create_author(lms_program_author)
    author = Author.find_by_email(lms_program_author)
    return author if author
    author = Author.new(email: lms_program_author)
    author if author.save(validate: false)
  end

  def zedental_program(lms_program)
    Program.where('lms_data @> ?', {_id: lms_program['_id'] }.to_json).first
  end
end
