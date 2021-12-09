module SessionsHelper
  def sessions_select(program)
    program.sessions_with_future_end_date_with_products.map do |session|
      [
        present_session_date_range(
          session.lms_data['startDate'],
          session.lms_data['endDate']
        ),
        "product-#{session.products.last.id}-session-#{session.id}"
      ]
    end
    program.sessions_with_future_end_date_without_products.map do |session|
      [
        present_session_date_range(
          session.lms_data['startDate'],
          session.lms_data['endDate']
        ),
        "product-#{program.products.last.id}-session-#{session.id}"
      ]
    end
  end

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
