module LmsHelper
  def pedagogical_space_path(opts = {})
    main_app.sso_path(lms_learning_item_global_id: opts[:lms_learning_item_global_id])
  end
end
