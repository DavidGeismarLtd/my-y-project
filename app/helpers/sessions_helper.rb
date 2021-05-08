module SessionsHelper
  def sessions_select(sessions)
    sessions.map do |session|
      [
        present_session_date_range(
          session.lms_data['startDate'],
          session.lms_data['endDate']
        ),
        "product-#{session.active_product&.id}-session-#{session.id}"
      ]
    end
  end

  def present_session_date_range(startDate, endDate)
    "Du #{session_formatted_date(startDate)} au #{session_formatted_date(endDate)}"
  end

  def session_formatted_date(date)
    l(date.to_date, format: '%d. %B %Y')
  end

  # can a product be free ???
  def session_price(session)
    humanized_money_with_symbol session.price
  end
end
