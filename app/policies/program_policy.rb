class ProgramPolicy
  attr_reader :record

  def initialize(user, record)
      @user = user
      @record = record
  end

  def show?
    record.published?
  end
end
