module Moodle
  class CoursesController < ApplicationController
    skip_before_action :authenticate_user!
    before_action :set_variant_based_on_account, only: [:show]

    def show
      @course = Moodle::Course.friendly.find(params[:id])
    end

    private

    def set_variant_based_on_account
      account = current_tenant
      return unless account

      variant_name = account.name.downcase.parameterize(separator: '_')
      template_path = Rails.root.join('app', 'views', 'moodle', 'courses', "show.html+#{variant_name}.erb")
      return unless File.exist?(template_path)

      request.variant = variant_name.to_sym

      # Rails will use the default `show.html.erb` if the variant template does not exist
    end
  end
end
