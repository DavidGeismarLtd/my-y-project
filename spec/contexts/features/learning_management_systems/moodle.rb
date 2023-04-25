require 'rails_helper'

RSpec.shared_context 'learning_management_systems/moodle', shared_context: :metadata do
  let(:lms_type) { 'moodle' }
end
