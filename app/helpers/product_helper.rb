module ProductHelper
  include ActionView::Helpers::DateHelper
  def product_registrable_ctas(product, cart_has_product, mobile_banner = false)
    return product_cta_for_training_request(product) if product.acquisition_mode_training_request?

    if current_user&.organization_owner?
      product_cta_for_organization_owner(current_user, product)
    elsif current_user&.has_access_to_product?(product)
      current_user_has_access_to_product_cta(current_user, product)
    elsif product.should_display_sessions_selector?
      product_display_sessions_selector_cta(product, cart_has_product)
    elsif product.acquisition_mode_free?
      product_acquisition_mode_free_cta(product)
    elsif product.acquisition_mode_subscription?
      product_acquisition_mode_subscription_cta(product)
    elsif mobile_banner
      buy_now_cta(product)
    else
      default_desktop_ctas(product, cart_has_product)
    end
  end

  def product_cta_for_training_request(product)
    render 'components/training_request_modal', ticket: Ticket.new, product_id: product.id
  end

  def default_desktop_ctas(product, cart_has_product)
    if cart_has_product
      content_tag :div do
        content_tag(:div, class: 'mb-4') do
          access_cart_cta
        end + buy_now_cta(product)
      end
    else
      content_tag :div do
        content_tag(:div, class: 'mb-4') do
          add_to_cart_cta(product)
        end + buy_now_cta(product)
      end
    end
  end

  def buy_now_cta(product)
    component(
      :button_primary,
      t('views.products.show.buy_now_cta'),
      direct_checkouts_path(checkout: {
                              product_id: product.id,
                              learning_item_global_id: product.learning_item_global_id
                            })
    )
  end

  def add_to_cart_cta(product)
    component(
      :button_secondary,
      t('ctas.cart.add'),
      add_to_cart_path(
        checkout: {
          product_id: product.id,
          learning_item_global_id: product.learning_item_global_id
        }
      )
    )
  end

  def access_cart_cta
    component(
      :button_tertiary,
      t('ctas.cart.access'),
      cart_path
    )
  end

  def product_cta_for_organization_owner(user, product)
    if product.acquisition_mode_free?
      component :button_secondary, t('views.products.show.train_collaborators'), organization_path(user.organization)
    else
      select_quantity_modal(product)
    end
  end

  def select_quantity_modal(product)
    component :modal, wide: false, title: t('views.products.show.select_quantity.label') do |c|
      c.with_button do
        component :button_secondary, t('views.products.show.train_collaborators'), '#',
                  data: { action: 'click->modal#open' }
      end
      render(
        'organizations/select_quantity/modal',
        product:,
        with_add_to_cart: true,
        with_cancel_button: false,
        with_close_button: true
      )
    end
  end

  def current_user_has_access_to_product_cta(current_user, product)
    component(
      :button_primary,
      t('views.products.show.access_course.cta_text'),
      pedagogical_space_path(
        lms_learning_item_global_id: current_user&.registration_for_product(product)&.learning_item&.to_global_id&.to_s
      ),
      {
        data: {
          confirm: I18n.t('views.products.show.access_course.confirm_redirection')
        },
        target: '_blank'
      }
    )
  end

  def product_display_sessions_selector_cta(product, cart_has_product)
    if cart_has_product
      component(
        :button_tertiary,
        t('ctas.cart.access'),
        cart_path
      )
    else
      component(
        :button_primary,
        t('views.programs.show.session_selectable_cta'),
        sessions_modal_path(locale: I18n.locale, program_id: product.learning_item.id, product_id: product.id),
        { data: data_remote_modal, remote: true }
      )
    end
  end

  def product_acquisition_mode_free_cta(product)
    component(
      :button_primary,
      t('views.products.show.free_subscribe_cta'),
      direct_checkouts_path(
        checkout: {
          product_id: product.id,
          learning_item_global_id: product.learning_item_global_id
        }
      )
    )
  end

  def product_acquisition_mode_subscription_cta(product)
    component(
      :button_primary,
      t('views.products.show.subscribe_cta'),
      direct_checkouts_path(
        checkout: {
          product_id: product.id,
          learning_item_global_id: product.learning_item_global_id
        }
      )
    )
  end

  def format_price(product, price_cents)
    return I18n.t('views.products.show.price_free') if product.acquisition_mode_free?

    humanized_price = Money.from_cents(price_cents, current_currency.code).format

    return price_format_for_subscription(product, humanized_price) if product.acquisition_mode_subscription?

    humanized_price
  end

  def price_format_for_subscription(product, humanized_price)
    %(
      #{humanized_price} /
      #{I18n.t("views.price_recurring_interval.short.#{product.price_recurring_interval}")}
    )
  end

  def buy_cta_text(product)
    return I18n.t('views.products.show.free_subscribe_cta') if product.acquisition_mode_free?
    return I18n.t('views.products.show.subscribe_cta') if product.acquisition_mode_subscription?

    I18n.t('views.products.show.buy_now_cta')
  end

  def present_duration(product)
    distance_of_time_in_words(product.duration_in_minutes.minutes)
  end
end
