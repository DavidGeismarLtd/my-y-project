module Sellsy
  class CreationError < StandardError; end

  def send_request(method, params)
    uri = URI('https://apifeed.sellsy.com/0/')

    # Create client
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.verify_mode = OpenSSL::SSL::VERIFY_PEER
    data = {
      'request' => '1',
      'io_mode' => 'json',
      'do_in' => "{\"method\":\"#{method}\",\"params\": #{params.to_json}}"
    }
    body = URI.encode_www_form(data)

    # Create Request
    req =  Net::HTTP::Post.new(uri)

    # Add headers
    req.add_field 'Authorization', auth_headers
    req.add_field 'Content-Type', 'application/x-www-form-urlencoded; charset=utf-8'
    # Set body
    req.body = body

    # Fetch Request
    res = http.request(req)
    Rails.logger.info "Response HTTP Status Code: #{res.code}"
    Rails.logger.info "Response HTTP Response Body: #{res.body}"
    JSON.parse(res.body)
  rescue StandardError => e
    Rails.logger.error "HTTP Request failed (#{e.message})"
    { error: e.message }
  end

  def auth_headers
    <<-AUTH_HEADERS.squish
      OAuth oauth_callback=\"zedendal.com%2Fauth\",
      oauth_consumer_key=\"#{ENV.fetch('SELLSY_CONSUMER_KEY')}\",
      oauth_nonce=\"#{Digest::MD5.hexdigest((Time.now.to_i + (0..1000).to_a.sample).to_s)}\",
      oauth_signature=\"#{ENV.fetch('SELLSY_OAUTH_SIGNATURE')}\",
      oauth_signature_method=\"PLAINTEXT\", oauth_timestamp=\"#{Time.zone.now.to_i}\",
      oauth_token=\"#{ENV.fetch('SELLSY_USER_KEY')}\",
      oauth_version=\"1.0\"
    AUTH_HEADERS
  end
end
