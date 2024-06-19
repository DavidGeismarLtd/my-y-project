module FriendlyIdDisabler
  extend ActiveSupport::Concern
  included do
    # Disable friendly id in all active admin controllers
    prepend_around_action :disable_friendly_id
  end

  def disable_friendly_id(&)
    FriendlyId::Disabler.disable_friendly_id(&)
  end
end
