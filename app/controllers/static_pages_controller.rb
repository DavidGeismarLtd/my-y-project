class StaticPagesController < ApplicationController
  def about; end

  def home
    @categories = Category.all
    @featured_trainings = Training.featured
  end
end
