class FaqItemsController < ApplicationController
  skip_before_action :authenticate_user!

  def index
    @faq_items = FaqItem.all
  end
end
