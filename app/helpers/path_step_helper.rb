module PathStepHelper
  def icon_for_step(step_type)
    case step_type
    when 'program'
      image_tag('https://static.360learning.com/client/assets/images/platform/paths/library/medal.svg',
                class: 'h-6 w-6')
    when 'course'
      svg_icon(name: 'three_sixty_learning/course', classes: 'h-5 w-5')
    when 'assessment'
      svg_icon(name: 'svg/three_sixty_learning/assessment', classes: 'h-5 w-5')
    when 'path'
      image_tag('https://static.360learning.com/client/assets/images/platform/paths/library/medal.svg',
                class: 'h-6 w-6')
    when 'classroom'
      svg_icon(name: 'svg/three_sixty_learning/classroom', classes: 'h-5 w-5')
    end
  end
end
