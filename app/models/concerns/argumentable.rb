module Argumentable
  extend ActiveSupport::Concern
  included do
    has_many :arguments_argumentables, as: :argumentable, dependent: :destroy
    has_many :arguments, through: :arguments_argumentables, dependent: :destroy
  end
end
