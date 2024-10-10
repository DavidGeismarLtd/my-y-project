require 'httparty'

module RiseUp
  class RiseUp::CustomHeaderApi
    include HTTParty

    # Initialize the class with a custom base URL for each client
    def initialize(base_url)
      @base_url = base_url
    end

    # GET: Fetch one or more custom headers
    def get_custom_headers(id: nil, limit: nil, page: nil, sort: nil)
      url = id ? "#{@base_url}/custom-header/#{id}" : "#{@base_url}/custom-header"
      options = {
        query: {
          limit: limit,
          page: page,
          sort: sort
        }.compact  # Remove nil parameters
      }
      response = get(url, options)
      handle_response(response)
    end

    # POST: Create a new custom header
    def create_custom_header(link_name:, link_url: nil, user_group_ids: [], parent_id: 0, jwt_secret_key:, external: false)
      url = "#{@base_url}/custom-header"
      body = {
        link_name: link_name,
        link_url: link_url,
        user_group_ids: user_group_ids,
        parent_id: parent_id,
        jwt_secret_key: jwt_secret_key,
        external: external
      }
      response = self.class.post(url, body: body.to_json, headers: default_headers)
      handle_response(response)
    end

    # PUT: Update an existing custom header
    def update_custom_header(id:, link_name:, link_url: nil, user_group_ids: [], parent_id: 0, jwt_secret_key:, external: false)
      url = "#{@base_url}/custom-header/#{id}"
      body = {
        link_name: link_name,
        link_url: link_url,
        user_group_ids: user_group_ids,
        parent_id: parent_id,
        jwt_secret_key: jwt_secret_key,
        external: external
      }
      response =  self.class.put(url, body: body.to_json, headers: default_headers)
      handle_response(response)
    end

    # DELETE: Delete a custom header
    def delete_custom_header(id)
      url = "#{@base_url}/custom-header/#{id}"
      response = self.class.delete(url, headers: default_headers)
      handle_response(response)
    end

    private

    # Default headers for requests
    def default_headers
      {
        'Content-Type' => 'application/json'
      }
    end

    # Response handler to deal with common API response scenarios
    def handle_response(response)
      case response.code
      when 200, 201, 204
        response.parsed_response
      when 400
        raise "400 Bad Request: #{response.parsed_response}"
      when 401
        raise "401 Unauthorized: You do not have permission to perform this action."
      when 404
        raise "404 Not Found: The requested resource was not found."
      else
        raise "Error: #{response.code} - #{response.message}"
      end
    end
  end
end