module Moodle
  class CoursesController < ApplicationController
    skip_before_action :authenticate_user!

    def show
      @course = Moodle::Course.friendly.find(params[:id])
    end

    def index
      @courses = Moodle::Course.visible
    end
  end
end
