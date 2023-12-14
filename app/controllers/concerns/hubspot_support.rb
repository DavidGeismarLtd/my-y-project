module HubspotSupport
  extend ActiveSupport::Concern

  def find_or_create_hubspot_contact(email)
    contact = ::Hubspot::Contact.find_by_email(email)
    return contact if contact

    Hubspot::Contact.create!(email)
  end

  def add_contact_to_hubspot_list(list_id, email)
    list = find_list(list_id)
    contact = find_or_create_hubspot_contact(email)
    list.add([contact])
  end

  def find_list(list_id)
    ::Hubspot::ContactList.find([list_id]).first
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
