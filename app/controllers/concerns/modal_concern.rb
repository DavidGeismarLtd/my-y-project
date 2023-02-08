module ModalConcern
  SKIP_BEFORE_FILTERS_MODAL = %i[
    verify_authenticity_token
    check_admin_mode
    set_datalayer_actions
    set_global_editables
  ].freeze

  def self.skip_for_modal_methods(method_names)
    skip_before_action(*SKIP_BEFORE_FILTERS_MODAL, only: method_names])
  end

  def render_modal(view_name = nil)
    if view_name
      render view_name, layout: 'remote_modal'
    else
      render layout: 'remote_modal'
    end
  end
end