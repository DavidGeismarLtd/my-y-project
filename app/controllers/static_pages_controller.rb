class StaticPagesController < ApplicationController
  def about
    @categories = Category.all
  end

  def home
    @categories = Category.all
    @featured_trainings = Training.featured
  end

  def thank_you;  end
end
