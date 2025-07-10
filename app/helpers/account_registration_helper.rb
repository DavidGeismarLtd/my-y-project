module AccountRegistrationHelper
  def available_languages_options
    [
      %w[English en],
      %w[French fr],
      %w[Spanish es]
    ]
  end

  def available_currency_options
    [
      %w[Euro EUR],
      ['US Dollar', 'USD'],
      ['British Pound', 'GBP']
    ]
  end

  def lms_type_options
    [
      ['No LMS', 'no_lms'],
      %w[Moodle moodle],
      ['Rise Up', 'rise_up'],
      %w[360Learning three_sixty_learning]
    ]
  end
end
