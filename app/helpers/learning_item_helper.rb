module LearningItemHelper
  def display_program_duration(program)
    program.duration_in_hours.positive? || program.duration_in_minutes.positive?
  end

  def program_duration_presenter(program)
    total_duration = "#{program_duration_hours_presenter(program)} #{program_duration_unit_minutes_presenter(program)}"

    "- #{total_duration}" if total_duration.present?
  end

  def program_duration_hours_presenter(program)
    if program&.duration_in_hours&.positive?
      I18n.t('views.programs.show.program_duration.hours',
             hours: program.duration_in_hours)
    end
  end

  def program_duration_unit_minutes_presenter(program)
    if program&.duration_in_minutes&.positive?
      I18n.t('views.programs.show.program_duration.minutes',
             minutes: program.duration_in_minutes)
    end
  end

  def program_duration_unit_hours(program)
    return 'hours' if program.duration_in_hours > 1

    return 'hour' if program.duration_in_hours == 1
  end

  def program_duration_unit_minutes(program)
    return 'minutes' if program.duration_in_minutes > 1

    return 'minute' if program.duration_in_minutes == 1
  end
end
