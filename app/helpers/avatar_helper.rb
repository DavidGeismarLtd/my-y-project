module AvatarHelper
  def avatar(author, klasses = nil)
    image_tag(avatar_url(author), class: klasses)
  end

  def avatar_url(author)
    if author&.avatar&.attached?
      cl_image_path(
        author&.avatar&.key,
        transformation: [
          { gravity: 'face:auto' },
          { width: 200, height: 200, crop: 'fill' }
        ]
      )
    else
      image_url('user_icon.png')
    end
  end
end
