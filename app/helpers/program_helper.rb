module ProgramHelper
  def display_program_duration(program)
    program.duration_in_hours.positive? || program.duration_in_minutes.positive?
  end
end
