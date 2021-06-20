module CourseHelper
  def preview_classes(course)
    if course.preview_video_url.present?
      'open-modal cursor-pointer video-preview-modal-open light-bg-primary flex justify-between items-center video-preview-modal-open'
    else
      'bg-gray-200'
    end
  end

  def preview_attributes(course_program)
    if course_program.preview_video_url.present?
      "data-preview-url=#{course_program.preview_video_url}?rel=1&enablejsapi=1 data-target-id=video-preview-modal"
    end
  end
end
