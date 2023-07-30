module ViewMethodsMock
  extend ActiveSupport::Concern
  def skills
    raise 'Should be mocked'
  end

  def languages
    raise 'Should be mocked'
  end

  def organization
    raise 'Should be mocked'
  end

  def categories
    raise 'Should be mocked'
  end

  def products_available_for_registrations
    raise 'Should be mocked'
  end
end
