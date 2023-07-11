module TranslatableSupport
  extend ActiveSupport::Concern
  included do
    extend Mobility
  end
end
