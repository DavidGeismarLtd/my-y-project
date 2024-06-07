# disables friendly id in the context of the admin controller
module FriendlyIdDisablerSupport
  extend ActiveSupport::Concern

  # Override again the to_param method to provide conditional support for friendly id
  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? id&.to_s : super
  end
end
