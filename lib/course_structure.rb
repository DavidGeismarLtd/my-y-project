# frozen_string_literal: true

# optional class to compute course structure from flat lms api responses
class CourseStructure
  attr_reader :structure

  def initialize(elements = [])
    @structure = format(elements)
  end

  def format(elements)
    elements.reduce({}) do |structure, element|
      title = element['title']
      mod, course = title.split('-')
      structure[mod] ||= []
      structure[mod].push course
    end
  end
end
