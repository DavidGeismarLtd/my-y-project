module Yunoo
  class PathsController < ApplicationController
    layout 'learning_management_system/application'

    def show
      @path = Yunoo::Path.find(params[:id])
      authorize @path
      @steps = @path.paths_steps.order(:position)
    end

    def index
      @paths = policy_scope(Yunoo::Path)
    end

    def show_step
      @path = Yunoo::Path.find(params[:path_id])
      @current_step = @path.paths_steps.find(params[:id])
      authorize @current_step
      @next_step = @path.paths_steps.where('position > ?', @current_step.position).order(:position).first
      @prev_step = @path.paths_steps.where('position < ?', @current_step.position).order(position: :desc).first
    end

    # Add a finish action
    def finish
      # Logic for finish screen
    end
  end
end
