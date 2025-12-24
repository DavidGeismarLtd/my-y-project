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

  def session_formatted_date_time(datetime)
    l(datetime, format: '%d. %b %Y %H:%M')
  end

  # Formats datetime and converts it to the browser's local timezone using JavaScript
  # The datetime is stored in UTC in the database and will be displayed in the user's browser timezone
  # Usage: <%= session_formatted_date_time_browser_tz(session.start_date) %>
  def session_formatted_date_time_browser_tz(datetime)
    content_tag(
      :span,
      l(datetime, format: '%d. %b %Y %H:%M'),
      data: {
        controller: 'local-time',
        utc_time: datetime.utc.iso8601,
        format: 'datetime'
      }
    )
  end

  def available_seats_class(session)
    return 'bg-yellow-100 text-yellow-500' if session.available_seats_count.present?

    'bg-green-100 text-green-600'
  end

  def available_seats_tag(session)
    if session.available_seats_count.present?
      if session.available_seats_count.zero?
        I18n.t('views.sessions.no_seats_available')
      else
        I18n.t('views.sessions.available_seats', count: session.available_seats_count)
      end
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
