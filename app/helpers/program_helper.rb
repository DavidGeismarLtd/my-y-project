module ProgramHelper
  def display_program_duration(program)
    program.duration_in_hours.positive? || program.duration_in_minutes.positive?
  end

  def program_duration_unit_hours(program)
    if program.duration_in_hours > 1
      'hours'
    elsif program.duration_in_hours == 1
      'hour'
    end
  end

  def program_duration_unit_minutes(program)
    if program.duration_in_minutes > 1
      'minutes'
    elsif program.duration_in_minutes == 1
      'minute'
    end
  end

  def program_short_yunoo_title(program)
    program.yunoo_title[0..69] if program.yunoo_title
  end
end
