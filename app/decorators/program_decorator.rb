# app/decorators/program_decorator.rb
class ProgramDecorator < Draper::Decorator
  delegate_all

  def program_next_session_tag
    return unless open_for_registrations_session && upcoming_date.nil?

    h.content_tag :div, class: 'tag accent-tag' do
      "#{I18n.t(
        'views.programs.next_session_tag'
      )} #{h.session_formatted_date(
        open_for_registrations_session.startDate
      )}"
    end
  end

  def program_price_format
    return 'NA' if active_product.nil? && session_subscription_mode_auto?

    if session_subscription_mode_selectable?
      return "#{I18n.t('views.programs.price.starting_from')} #{humanized_money_with_symbol(starting_price)}"
    end

    humanized_money_with_symbol price
  end

  def program_cta(klasses, html_id)
    return program_upcoming_cta if upcoming?

    return program_session_selectable_cta if selectable?

    program_buy_cta(klasses, html_id)
  end

  def program_upcoming_cta
    if upcoming_date
      h.content_tag :div, class: 'upcoming-tag accent-tag' do
        "#{I18n.t('views.programs.date.starting_from')} #{l(upcoming_date, format: '%d. %b %Y')}"
      end
    else
      h.content_tag :div, class: 'upcoming-tag uppercase accent-tag' do
        I18n.t('views.programs.upcoming_tag')
      end
    end
  end

  def program_buy_cta(klasses, html_id)
    h.link_to(
      I18n.t('views.programs.show.buy_cta'),
      h.checkout_path(
        add_to_cart: {
          product_id: active_product.id,
          session_id: open_for_registrations_session.id
        }
      ),
      id: html_id,
      class: klasses,
      data: {
        'program-id': id,
        'session-id': open_for_registrations_session.id
      },
      remote: h.ready_to_checkout?,
      method: :post
    )
  end

  def program_session_selectable_cta
    h.content_tag :button, class: 'select-session-open lg:inline-block btn btn-primary text-gray-200 inline-block mb-4' do
      I18n.t('views.programs.show.session_selectable_cta')
    end
  end

  def program_starting_date_tag
    h.content_tag :div, class: 'tag mx-1 accent-tag' do
      if open_for_registrations_session
        Date.parse(open_for_registrations_session.startDate).strftime('%d/%m/%Y')
      elsif upcoming_date
        upcoming_date.strftime('%d/%m/%Y')
      else
        I18n.t('views.programs.upcoming_tag')
      end
    end
  end
end
