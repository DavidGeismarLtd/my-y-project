module SessionsHelper
  def sessions_select(sessions)
    sessions.map do |session|
      [
        "#{session.lms_data['startDate'].to_datetime.strftime('%d/%m/%Y')} - #{session.lms_data['endDate'].to_datetime.strftime('%d/%m/%Y')}",
        session.active_product&.id
      ]
    end
  end

  # can a product be free ???
  def session_price(session)
    "#{session.price_in_euros}€"
  end
end
