class TrainingsController < ApplicationController
  def index
    @category = Category.find_by(name: trainings_params[:cat].gsub('_', ' '))
    @trainings = @category.nil? ? Training.all : @category.trainings
  end

  private

  def trainings_params
    params[:cat] = 'all' if params[:cat].nil?
    params.permit(:cat)
  end
end
