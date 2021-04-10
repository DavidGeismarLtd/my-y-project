module AvatarHelper
  def avatar(author, klasses = nil)
    if author&.avatar&.attached?
      image_tag(avatar_url(@program.author), class: klasses)
    else
      image_tag('user_icon.png', class: klasses)
    end
  end

  def avatar_url(author)
    if author&.avatar&.attached?
      return cl_image_path(
        author&.avatar&.key,
        transformation: [
          { gravity: 'face:auto' },
          { width: 200, height: 200, crop: 'fill' }
        ]
      )
    end

    'https://i.pinimg.com/236x/d5/1f/9c/d51f9c13c87f0de52c6cec818da13561.jpg'
  end
end
