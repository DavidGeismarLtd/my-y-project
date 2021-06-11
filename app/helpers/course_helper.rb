module CourseHelper
  def preview_classes(course)
    if course.preview_video_url.present?
      'cursor-pointer video-preview-modal-open bg-blue-500 bg-opacity-25 flex justify-between items-center'
    else
      'bg-gray-200'
    end
  end
end
