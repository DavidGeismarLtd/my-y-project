# frozen_string_literal: true

# Improving upon
# https://github.com/oivoodoo/devise_masquerade/blob/master/lib/devise_masquerade/controllers/url_helpers.rb
module MasqueradesUrlHelper
  def masquerade_url(resource, *args)
    scope = Devise::Mapping.find_scope!(resource)

    opts = args.shift || {}
    opts[:masqueraded_resource_class] = resource.class.name

    opts[Devise.masquerade_param] = resource.masquerade_key

    send("#{scope}_masquerade_index_url", opts, *args)
  end

  def back_masquerade_path(resource, *args)
    scope = Devise::Mapping.find_scope!(resource)

    opts = args.shift || {}
    opts[:masqueraded_resource_class] = resource.class.name

    send("back_#{scope}_masquerade_index_url", opts, *args)
  end
end
