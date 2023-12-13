module HubspotSupport
  extend ActiveSupport::Concern

  def hubspot_client
    Hubspot::Client.new(access_token: ENV.fetch('HUBSPOT_TOKEN'))
  end

  def find_or_create_hubspot_contact(email)
    contact_id = find_hubspot_contact(email)
    contact_id ||= create_hubspot_contact(email)
    contact_id
  end

  def create_hubspot_contact(email)
    client = hubspot_client
    simple_public_object_input = Hubspot::CRM::Contacts::SimplePublicObjectInput.new(
      properties: {
        'email' => email
      }
    )

    begin
      contact = client.create(simple_public_object_input)
      return contact.id
    rescue Hubspot::Crm::Contacts::ApiError => e
      puts "Error when calling ContactsApi->create: #{e}"
    end

    nil
  end

  def find_hubspot_contact(email)
    client = hubspot_client

    begin
      search_request = Hubspot::Crm::Contacts::PublicObjectSearchRequest.new(
        filter_groups: [{
          filters: [{
            propertyName: 'email',
            operator: 'EQ',
            value: email
          }]
        }]
      )
      search_results = client.search(search_request)

      return search_results.results.first.id unless search_results.results.empty?
    rescue Hubspot::Crm::Contacts::ApiError => e
      puts "Error when searching for contact: #{e}"
    end

    nil
  end

  def add_hubspot_contact_to_hubspot_list(contact_id)
    list_id = '1'  # Replace with your actual list ID
    client = hubspot_client

    begin
      client.add_contact_to_list(list_id, [contact_id])
    rescue StandardError
      puts "Error when calling ListsApi->add_contact_to_list: #{e}"
    end
  end
end
