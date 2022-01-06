module ProgramHelper
  SMALL_CARD_TITLE_CHAR_LIMIT = 69
  def display_program_duration(program)
    program.duration_in_hours.positive? || program.duration_in_minutes.positive?
  end

  def program_duration_unit_hours(program)
    return 'hours' if program.duration_in_hours > 1

    return 'hour' if program.duration_in_hours == 1
  end

  def program_duration_unit_minutes(program)
    return 'minutes' if program.duration_in_minutes > 1

    return 'minute' if program.duration_in_minutes == 1
  end

  def program_short_yunoo_title(program)
    program.yunoo_title[0..SMALL_CARD_TITLE_CHAR_LIMIT] if program.yunoo_title
  end
end
