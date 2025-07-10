module EntityHelper
  def entity_logo_url(entity)
    return image_url('user_icon.png') unless entity&.logo&.key

    cl_image_path(
      entity.logo.key,
      secure: true
    )
  end

  def entity_banner_url(entity)
    return image_url('user_icon.png') unless entity&.banner&.key

    cl_image_path(
      entity.banner.key,
      secure: true
    )
  end
end
