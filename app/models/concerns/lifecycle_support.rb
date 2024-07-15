module LifecycleSupport
  extend ActiveSupport::Concern
  included do
    enum lifecycle: { live: 'live', archived: 'archived' },
         _prefix: :lifecycle
    # default_scope { where(lifecycle: 'live') }
  end
end
