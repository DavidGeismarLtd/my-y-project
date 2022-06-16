# frozen_string_literal: true

# TODO: add logs
namespace :sessions do
  desc 'update full sessions'
  task update_full_sessions: :environment do
    Product.published.find_each do |product|
      if product.program && program.session_subscription_mode_selectable?
        program.sessions_with_future_end_date.each do |session|
          session.update(
            full: session.fully_booked_from_lms?
          )
        end
      end
    end
  end
end
