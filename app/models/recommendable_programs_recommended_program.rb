# == Schema Information
#
# Table name: recommendable_programs_recommended_programs
#
#  id                       :bigint           not null, primary key
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  recommendable_program_id :integer          not null
#  recommended_program_id   :integer          not null
#
# Indexes
#
#  recommendable_recommended_programs  (recommendable_program_id,recommended_program_id) UNIQUE
#
class RecommendableProgramsRecommendedProgram < ApplicationRecord
  belongs_to :recommended_program, class_name: 'Program'
  belongs_to :recommendable_program, class_name: 'Program'
end
