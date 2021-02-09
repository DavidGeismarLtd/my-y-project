class Create360LearningSessionsService
  PERIODICITY = 1.week.freeze

  attr_accessor :program

  def initialize(program:)
    self.program = program
  end

  class << self
    def call(*args)
      new(*args).call
    end
  end

  def call
    Session.create_with_360(
      program: program,
      start_date: start_date,
      end_date: end_date
    )
  end

  private

  def start_date
    last_future_session ? Time.parse(last_future_session.lms_data['startDate']) + PERIODICITY : Time.current
  end

  def end_date
    last_future_session ? start_date + Session.default_duration(program) : Time.current + Session.default_duration(program)
  end

  def last_future_session
    program.last_future_session
  end
end
