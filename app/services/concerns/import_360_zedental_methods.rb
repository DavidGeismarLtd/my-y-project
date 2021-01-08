# frozen_string_literal: true
# utilities methods for sync service

module Import360ZedentalMethods
  def create_or_update_zedental_program(lms_program)
    exiting_zed_program = existing_program(lms_program['_id'])
    if exiting_zed_program
      exiting_zed_program.update_attribute('lms_data', lms_program)
    else
      program = Program.new(
        title: lms_program['name'],
        lms_data: lms_program,
        author_id: get_or_create_author(lms_program['author']).id
      )
      program.save!(context: :import)
    end
  end

  def create_or_update_zedental_group(lms_group)
    existing_zed_group = existing_group(lms_group['_id'])
    program = get_group_program(lms_group['_id'])
    if existing_zed_group
      existing_zed_group.update!(
        lms_data: lms_group,
        program_id: program&.id
      )
    else
      group = Group.create!(
        lms_data: lms_group,
        program_id: program&.id
      )
      if program
        program.group = group
        program.save!(context: :import)
      end
    end
  end

  def get_group_program(lms_group_id)
    lms_program_session = @client.get_group_programs(lms_group_id).first
    return unless lms_program_session

    existing_program(lms_program_session['programTemplate'])
  end

  def get_or_create_author(lms_program_author)
    author = Author.find_by_email(lms_program_author)
    return author if author

    author = Author.new(email: lms_program_author)
    author if author.save(validate: false)
  end

  def existing_group(lms_group_id)
    Group.where(
      'lms_data @> ?',
      { _id: lms_group_id }.to_json
    ).first
  end

  def existing_program(lms_program_id)
    Program.where(
      'lms_data @> ?',
      { _id: lms_program_id }.to_json
    ).first
  end
end
