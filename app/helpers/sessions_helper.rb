module SessionsHelper
  def present_session_date_range(start_date, end_date)
    "#{I18n.t('views.sessions.from')} \
    #{session_formatted_date(start_date)} \
    #{I18n.t('views.sessions.to')} \
    #{session_formatted_date(end_date)}"
  end

  def session_formatted_date(date)
    l(date.to_date, format: '%d. %b %Y')
  end

  def available_seats_class(session)
    return 'bg-yellow-100 text-yellow-500' if session.available_seats_count.present?

    'bg-green-100 text-green-600'
  end

  def available_seats_tag(session)
    if session.available_seats_count.present?
      I18n.t('views.sessions.available_seats', available_seats_count: session.available_seats_count)
    else
      I18n.t('views.sessions.unlimited_seats')
    end
  end

  # can a product be free ???
  def format_session_price(price)
    return price if price == 'NA'

    humanized_money_with_symbol price
  end
end
