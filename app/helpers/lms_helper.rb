module LmsHelper
  def pedagogical_space_path(opts = {})
    if ActsAsTenant.current_tenant.lms_type_canvas_instructure?
      current_user.lms_data['destination']
    else
      main_app.sso_path(lms_learning_item_global_id: opts[:lms_learning_item_global_id])
    end
  end
end
