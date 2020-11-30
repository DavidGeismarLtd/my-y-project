module AvatarHelper
  def avatar_url(author)
    return cl_image_path(author&.avatar.key,  gravity: 'face:auto') if author&.avatar&.attached?
    'https://i.pinimg.com/236x/d5/1f/9c/d51f9c13c87f0de52c6cec818da13561.jpg'
  end
end
