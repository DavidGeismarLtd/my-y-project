# rename to learning managementsystems redirectscontroller
class SingleSignOnController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  def create
    return redirect_to(lms_base_url, allow_other_host: true) if !current_user.lms_email || !current_tenant.sso_active?

    redirect_to(lms_learning_item_url, allow_other_host: true)
  end

  private

  def lms_base_url
    case current_tenant.lms_type
    when 'moodle'
      current_tenant.moodle_lms_base_url
    when 'three_sixty_learning'
      current_tenant.three_sixty_learning_base_url
    when 'rise_up'
      current_tenant.rise_up_base_url
    when 'yunoo'
      yunoo_paths_path
    # ADD NEW LMS HERE
    when 'canvas_instructure'
      current_tenant.canvas_instructure_base_url
    end
  end

  def lms_learning_item_url
    SingleSignOn::BuildRedirectUrlService.call(
      user: current_user,
      learning_item_global_id: params[:lms_learning_item_global_id]
    )
  end
end
