# frozen_string_literal: true

class ModalComponent < ViewComponent::Base
  attr_reader :title, :body

  def initialize(title:, body:)
    @title = title
    @body = body
  end
end
