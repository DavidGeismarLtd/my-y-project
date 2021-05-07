# app/decorators/program_decorator.rb
class ProgramDecorator < Draper::Decorator
  def program_next_session_tag
    if open_for_registrations_session && upcoming_date.nil?
      content_tag :div, class: 'tag accent-tag' do
        "Prochaine session le #{program.open_for_registrations_session.startDate.to_date.strftime('%d/%m/%Y')}"
      end
    end
  end

  def program_price_format
    return 'NA €' if active_product.nil? && session_subscription_mode_auto?

    return "À partir de #{starting_price} €" if session_subscription_mode_selectable?

    "#{price_in_euros} €"
  end

  def program_cta(klasses, id)
    # upcoming tag
    # when program is status upcoming
    # or when published
    # but has no product
    # - in mode sliding
    #  - no session with future_start_date
    # - in mode unique
    #  - no session with future_en_date
    # in mode selectable
    # - no session with future_end_date
    # - sessions_with_future_end_date but no product on the program or in any of the sessions
    if program.is_not_open_for_sale? || (program.active_product.nil? && program.session_subscription_mode_auto?)
      return program_upcoming_cta(program)
    end

    if program.is_open_for_sale?

      # program in mode selectable && published => displays the select
      # logic for displaying the sessions inside the select but that's it
      # program has sessions_with_future_end_date
      # program has a product or sessions_with_future_end_date has a product
      return program_session_selectable_cta if program.session_subscription_mode_selectable? && open_sessions.present?

      # program is published + program has product + program is in mode unique or sliding
      program_buy_cta(klasses, id)
    end
  end

  def program_upcoming_cta(program)
    if program.upcoming_date
      content_tag :div, class: 'upcoming-tag accent-tag' do
        "À partir du #{program.upcoming_date.strftime('%d/%m/%Y')}"
      end
    else
      content_tag :div, class: 'upcoming-tag uppercase accent-tag' do
        'À venir'
      end
    end
  end

  def program_buy_cta(klasses, id)
    link_to(
      'acheter',
      checkout_path(add_to_cart: { product_id: program.active_product.id, session_id: program.open_for_registrations_session.id }),
      id: id,
      class: klasses,
      data: { 'program-id': program.id, 'session-id': program.open_for_registrations_session.id },
      remote: ready_to_checkout?,
      method: :post
    )
  end

  def program_session_selectable_cta
    content_tag :button, class: 'select-session-open lg:inline-block btn btn-primary text-gray-200 inline-block mb-4' do
      'VOIR LES SESSIONS'
    end
  end

  def program_starting_date_tag(program)
    content_tag :div, class: 'tag mx-1 accent-tag' do
      if program.open_for_registrations_session
        Date.parse(program.open_for_registrations_session.startDate).strftime('%d/%m/%Y')
      elsif program.upcoming_date
        program.upcoming_date.strftime('%d/%m/%Y')
      else
        'À venir'
      end
    end
  end
end
