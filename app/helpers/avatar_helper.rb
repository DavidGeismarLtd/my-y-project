module AvatarHelper
  def avatar(user, klasses = nil)
    return image_tag(avatar_url(user), class: klasses) if user&.avatar&.attached?

    image_tag('user_icon.png', class: klasses)
  end

  def avatar_url(user)
    return image_url('user_icon.png') unless user&.avatar&.key

    cl_image_path(
      user&.avatar&.key,
      transformation: [
        { gravity: 'face:auto' },
        { width: 200, height: 200, crop: 'fill' }
      ]
    )
  end
end
