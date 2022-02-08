module TrackingHelper
  def url_with_param(url, key, value)
    uri = URI.parse(url)
    new_query_ar = URI.decode_www_form(String(uri.query)) << [key, value]
    uri.query = URI.encode_www_form(new_query_ar)
    uri.to_s
  end
end
