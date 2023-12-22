module Yunoo
  class PathsController < ApplicationController
    def show
      @hide_footer = true
      @hide_header = true
      @path = Yunoo::Path.find(params[:id])
      @steps = @path.paths_steps.order(:position)
    end

    def show_step
      @hide_footer = true
      @hide_header = true
      @path = Yunoo::Path.find(params[:path_id])
      @current_step = @path.paths_steps.find(params[:id])
      @next_step = @path.paths_steps.where('position > ?', @current_step.position).order(:position).first
      @prev_step = @path.paths_steps.where('position < ?', @current_step.position).order(position: :desc).first
    end

    # Add a finish action
    def finish
      # Logic for finish screen
    end
  end
end
