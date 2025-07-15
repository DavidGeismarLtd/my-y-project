# frozen_string_literal: true

class StaticPagesController < ApplicationController
  layout 'platform', only: :platform_terms
  layout 'maintenance', only: :maintenance
  STANDARD_EDITABLE_PAGES = %i[
    privacy_policy
    terms
    maintenance
    contact
  ].freeze
  skip_before_action :authenticate_user!
  helper_method :page, :editables, :products_for_gtm, :event_type_for_gtm
  include CartSupport

  STANDARD_EDITABLE_PAGES.each do |page_name|
    define_method(page_name) {}
  end

  def thank_you
    return unless current_user

    if params[:free_product_id]
      @free_product = Product.find(params[:free_product_id])
      @registration = Registration.find_by(product_id: @free_product.id, user_id: current_user.id)
      @accessible_learning_item = @registration.learning_item
    end

    if params[:checkout_session_id] && current_tenant.payment_processor_stripe?
      @payment_transaction = PaymentTransaction.where("stripe_checkout_session ->> 'id' = '#{params[:checkout_session_id]}'")&.first
      @registration = @payment_transaction&.registrations&.last
      @reference = params[:checkout_session_id]
      @accessible_learning_item = @registration&.learning_item if @payment_transaction
    end

    if params[:registration_request_id]
      @registration_request = RegistrationRequest.find(params[:registration_request_id])
      if @registration_request&.status_accesses_unlocked? && @registration_request&.user.is_a?(Customer)
        @registration = @registration_request.registrations.last
        @accessible_learning_item = @registration.learning_item
      end
    end

    if params[:opportunity_id]
      @opportunity = Opportunity.find(params[:opportunity_id])
    end

    if params[:product_id]
      @product = Product.find(params[:product_id])
      @registration = Registration.find_by(product_id: @product.id, user_id: current_user.id)
      @accessible_learning_item = @registration.learning_item if @registration
    end

    if (params[:trxref] || params[:reference]) && current_tenant.payment_processor_paystack?
      @payment_transaction = PaymentTransaction.where("paystack_data ->> 'reference' = '#{params[:reference]}'")&.first
      @registration = @payment_transaction&.registrations&.last
      @accessible_learning_item = @registration&.learning_item if @payment_transaction
      @reference = params[:trxref] || params[:reference]
    end

    empty_cart
  end

  def platform_terms; end

  def select_account
    render_maglev_page('select-account') if maglev_site_enabled?
  end

  def contact
    render_maglev_page('contact') if maglev_site_enabled?
  end

  def privacy_policy
    render_maglev_page('privacy-policy') if maglev_site_enabled?
  end

  def terms
    render_maglev_page('terms') if maglev_site_enabled?
  end

  private

  def editables
    @editables ||=
      EditableFieldsCollection.new(
        value: editable_fields
      )
  end

  def products_for_gtm
    @products_for_gtm ||= if @payment_transaction
                            @payment_transaction.build_products_for_gtm
                          elsif @free_product
                            @free_product.build_free_product_for_gtm
                          end
  end

  def event_type_for_gtm
    return 'free_subscription' if @free_product

    return 'purchase' if @payment_transaction
  end

  def page
    @page ||= Page.find_by(name: params[:action])
  end

  def editable_fields
    @editable_fields ||= text_editable_fields + image_editable_fields
  end

  def text_editable_fields
    @text_editable_fields ||= page
                              .editable_fields
                              .where.not(kind: %w[background_image image])
  end

  def image_editable_fields
    @image_editable_fields ||= page
                               .editable_fields
                               .where(kind: %w[background_image image])
                               .includes([{ image_attachment: :blob }])
  end
end
