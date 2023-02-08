module ViewMethodsMock
  extend ActiveSupport::Concern
  def skills
    raise 'Should be mocked'
  end

  def languages
    raise 'Should be mocked'
  end

  def categories
    raise 'Should be mocked'
  end
end
