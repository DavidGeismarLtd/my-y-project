# == Schema Information
#
# Table name: courses
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_courses_on_lms_data  (lms_data) USING gin
#
require 'rails_helper'

RSpec.describe Course, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
