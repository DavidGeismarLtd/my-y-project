#!/usr/bin/env ruby
require 'vcr'

VCR.configure do |c|
  c.ignore_localhost = true
  c.ignore_hosts 'api.stripe.com'
  c.filter_sensitive_data('<STRIPE_SECRET_KEY>') { ENV['STRIPE_SECRET_KEY'] }
  c.cassette_library_dir = 'spec/vcr_cassettes'
  c.allow_http_connections_when_no_cassette = false
  c.hook_into :webmock
  c.configure_rspec_metadata!
  c.ignore_request do |req|
    # req.uri.include?('https://app.360learning.com/api/medias/program/')
  end
end
