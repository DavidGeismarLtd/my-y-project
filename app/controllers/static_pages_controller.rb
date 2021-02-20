# frozen_string_literal: true

class StaticPagesController < ApplicationController
  before_action :get_editable_fields
  include Cart

  def thank_you
    @editables = EditableFieldsCollection.new(value: @editable_fields)
    empty_cart
  end

  private

  def get_editable_fields
    @editable_fields = Page.find_by(name: params[:action]).editable_fields
  end
end
