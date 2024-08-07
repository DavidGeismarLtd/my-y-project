module Lms
  module SlugSupport
    extend ActiveSupport::Concern

    included do
      extend FriendlyId
      friendly_id :lms_name, use: :scoped, scope: :account_id
      validates :slug, uniqueness: { scope: :account_id }
    end

    # DOESN'T WORK NEEDS TO BE INCLUDED IN THE MODEL
    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
