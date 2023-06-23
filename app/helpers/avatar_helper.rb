module AvatarHelper
  def avatar(user, klasses = nil)
    return image_tag(avatar_url(user), class: klasses) if user&.avatar&.attached?

    image_tag('user_icon.png', class: klasses)
  end

  def author_image_url(author)
    return image_url('user_icon.png') unless author&.avatar&.key

    cl_image_path(
      author&.avatar&.key,
      transformation: [
        { gravity: 'face:auto' },
        { crop: 'fill' }
      ],
      secure: true
    )
  end

  def avatar_url(user)
    return image_url('user_icon.png') unless user&.avatar&.key

    cl_image_path(
      user&.avatar&.key,
      transformation: [
        { gravity: 'face:auto' },
        { width: 200, height: 200, crop: 'fill' }
      ],
      secure: true
    )
  end
end
