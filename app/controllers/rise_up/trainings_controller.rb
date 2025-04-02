module RiseUp
  class TrainingsController < ApplicationController
    skip_before_action :authenticate_user!

    def preview
      @training = Product.friendly.find(params[:id]).learning_item
      @jwt_token = ::RiseUp::JwtService.new(current_user).token
      @lms_id    = @training.lms_id
      @iframe_url = "https://partner.riseupcontent.ai/Training/view/#{@lms_id}?jwttoken=#{@jwt_token}&enroll=yes"
      
      render layout: false
    end
  end
end
