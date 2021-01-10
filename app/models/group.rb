# frozen_string_literal: true

class Group < ApplicationRecord
  has_one :program
  include Lms::Group
end
