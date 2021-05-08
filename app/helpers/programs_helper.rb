# frozen_string_literal: true

# helpers for programs
module ProgramsHelper
  def program_next_session_tag(program)
    if program.open_for_registrations_session && program.upcoming_date.nil?
      content_tag :div, class: 'tag accent-tag' do
        "#{I18n.t('views.programs.next_session_tag')} #{session_formatted_date(program.open_for_registrations_session.startDate)}"
      end
    end
  end

  def program_price_format(program)
    return 'NA' if program.active_product.nil? && program.session_subscription_mode_auto?

    if program.session_subscription_mode_selectable?
      return "#{I18n.t('views.programs.price.starting_from')} #{humanized_money_with_symbol(program.starting_price)}"
    end

    humanized_money_with_symbol program.price
  end

  def program_cta(program, open_sessions, klasses, id)
    if program.publication_status_upcoming? || !program.open_for_registrations_session || (program.active_product.nil? && program.session_subscription_mode_auto?)
      return program_upcoming_cta(program)
    end

    # open_sessions must have associated products
    if program.is_open_for_sale?
      return program_session_selectable_cta if program.session_subscription_mode_selectable? && open_sessions.present?

      program_buy_cta(program, klasses, id)
    end
  end

  def program_upcoming_cta(program)
    if program.upcoming_date
      content_tag :div, class: 'upcoming-tag accent-tag' do
        "À partir du #{program.upcoming_date.strftime('%d/%m/%Y')}"
      end
    else
      content_tag :div, class: 'upcoming-tag uppercase accent-tag' do
        I18n.t('views.programs.upcoming_tag')
      end
    end
  end

  def program_buy_cta(program, klasses, id)
    link_to(
      I18n.t('views.programs.show.buy_cta'),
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
        I18n.t('views.programs.upcoming_tag')
      end
    end
  end
end
