# == Schema Information
#
# Table name: moodle_modules
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer          default(0)
#  lifecycle           :string           default("live")
#  lms_data            :jsonb            not null
#  lms_name            :string
#  position            :integer
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#  lms_id              :string
#  section_id          :bigint           not null
#
# Indexes
#
#  index_moodle_modules_on_account_id             (account_id)
#  index_moodle_modules_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_moodle_modules_on_section_id             (section_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (section_id => moodle_sections.id)
#
module Moodle
  class Module < ApplicationRecord
    include LearningItemSupport
    include Lms::Moodle::Module
    include Lms::ModuleSupport
    belongs_to :section, foreign_key: 'section_id', class_name: 'Moodle::Section'
    validates :section, presence: true

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
