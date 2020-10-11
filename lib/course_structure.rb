class CourseStructure
  attr_reader :structure
  def initialize(elements = [])
    @structure = format(elements)
  end

  def format(elements)
    titles = elements.map{ |el| el["title"]}
    structure = {}
    titles.each do |title|
      mod, course = title.split('-')
      structure[mod] ||= []
      structure[mod].push course
    end
    structure
  end
end
