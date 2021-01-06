module Import360ZedentalMethods
  def create_or_update_zedental_program(lms_program)
    existing_program = zedental_program(lms_program['_id'])
    if existing_program
      update_existing_program(existing_program, lms_program)
    else
      create_program(lms_program)
    end
  end

  def create_or_update_zedental_group(lms_group)
    existing_group = zedental_group(lms_group)
    if existing_group
      update_existing_group(existing_group, lms_group)
    else
      create_group(lms_group)
    end
  end

  def update_existing_group(existing_group, lms_group)
    if existing_group.update(
      lms_data: lms_group,
      program_id: get_group_program(lms_group["_id"])
    )
      Rails.logger.info "Update group #{lms_group['name']}"
    else
      Rails.logger.info "An error occured while trying to update group #{lms_group['name']}"
    end
  end

  def update_existing_program(existing_program, lms_program)
    if existing_program.update_attribute('lms_data', lms_program)
      Rails.logger.info "Update program #{lms_program['name']}"
    else
      Rails.logger.info "An error occured while trying to update program #{lms_program['name']}"
    end
  end

  def create_group(lms_group)
    group = Group.new(
      lms_data: lms_group,
      program_id: get_group_program(lms_group["_id"])
    )
    if group.save
      Rails.logger.info "Imported group #{lms_group['name']}"
    else
      Rails.logger.info "An error occured importing group #{lms_group['name']}"
    end
  end

  def get_group_program(lms_group_id)
    lms_program_session = @client.get_group_programs(lms_group_id).first
    return unless lms_program_session
    zedental_program(lms_program_session["programTemplate"]).id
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

  def zedental_group(lms_group)
    Group.where('lms_data @> ?', { _id: lms_group['_id'] }.to_json).first
  end

  def zedental_program(lms_program_id)
    Program.where('lms_data @> ?', { _id: lms_program_id }.to_json).first
  end
end
