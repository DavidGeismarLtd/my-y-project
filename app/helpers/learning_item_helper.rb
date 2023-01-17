module LearningItemHelper
  def display_program_duration(program)
    program.duration_in_hours.positive? || program.duration_in_minutes.positive?
  end

  def program_duration_hours_presenter(program)
    return unless program&.duration_in_hours&.positive?

    I18n.t('views.programs.show.program_duration.hours',
           hours: program.duration_in_hours)
  end
end
