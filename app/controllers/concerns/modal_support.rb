module ModalSupport
  extend ActiveSupport::Concern
  SKIP_BEFORE_FILTERS_MODAL = %i[
    verify_authenticity_token
    check_admin_mode
    set_datalayer_actions
    set_global_editables
  ].freeze
  class_methods do
    def skip_for_modal_methods(method_names)
      skip_before_action(*SKIP_BEFORE_FILTERS_MODAL, only: method_names)
    end
  end
end
