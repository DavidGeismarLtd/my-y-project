module SessionsHelper
  def present_session_date_range(startDate, endDate)
    "#{I18n.t('views.sessions.from')} \
    #{session_formatted_date(startDate)} \
    #{I18n.t('views.sessions.to')} \
    #{session_formatted_date(endDate)}"
  end

  def session_formatted_date(date)
    l(date.to_date, format: '%d. %b %Y')
  end

  # can a product be free ???
  def format_session_price(price)
    return price if price == 'NA'

    humanized_money_with_symbol price
  end
end
