module SessionsHelper
  def sessions_select(sessions)
    sessions.map do |session|
      [
        "#{session.lms_data['startDate'].to_datetime.strftime('%d/%m/%Y')} - #{session.lms_data['endDate'].to_datetime.strftime('%d/%m/%Y')}",
        "product-#{session.active_product&.id}-session-#{session.id}"
      ]
    end
  end

  # can a product be free ???
  def session_price(session)
    "#{session.price_in_euros}€"
  end
end
