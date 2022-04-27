# frozen_string_literal: true

class StaticPagesController < ApplicationController
  layout 'platform', only: :platform_terms
  layout 'maintenance', only: :maintenance
  STANDARD_EDITABLE_PAGES = %i[
    privacy_policy
    terms
    maintenance
  ].freeze

  skip_before_action :authenticate_user!
  before_action :set_editable_fields, only: STANDARD_EDITABLE_PAGES + %i[contact]
  before_action :set_page, only: STANDARD_EDITABLE_PAGES + %i[contact thank_you platform_terms]
  include Cart

  STANDARD_EDITABLE_PAGES.each do |page_name|
    define_method(page_name) do
      @editables =
        EditableFieldsCollection.new(
          value: @editable_fields
        )
    end
  end

  def contact
    @editables =
      EditableFieldsCollection.new(
        value: @editable_fields
      )
    @contact_form = Ticket.new
  end

  def thank_you
    if params[:free_product_id]
      @free_product = Product.find(params[:free_product_id])
      @registration = Registration.find_by(product_id: @free_product.id, user_id: current_user.id)
      @accessible_learning_item = @registration.learning_item
    end
    if params[:checkout_session_id]
      @payment_transaction = PaymentTransaction.where("stripe_checkout_session ->> 'id' = '#{params[:checkout_session_id]}'")&.first
      @accessible_learning_item = @payment_transaction&.registrations&.last&.learning_item if @payment_transaction
    end
    @products_for_gtm = products_for_gtm
    empty_cart
  end

  def platform_terms; end

  private

  def products_for_gtm
    if @payment_transaction
      @payment_transaction.build_products_for_gtm
    elsif @free_product
      @free_product.build_free_product_for_gtm
    end
  end

  def set_page
    @page = Page.find_by(name: params[:action])
  end

  def set_editable_fields
    @editable_fields = text_editable_fields + image_editable_fields
  end

  def text_editable_fields
    @page
      .editable_fields
      .where.not(kind: %w[background_image image])
  end

  def image_editable_fields
    @page
      .editable_fields
      .where(kind: %w[background_image image])
      .includes([{ image_attachment: :blob }])
  end
end
