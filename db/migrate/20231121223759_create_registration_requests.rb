class CreateRegistrationRequests < ActiveRecord::Migration[7.0]
  def change
    create_table :registration_requests do |t|
      t.references :account, null: false, foreign_key: true
      t.references :organization, null: true, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: 'pending'
      t.jsonb :data, null: false, default: {}
      t.timestamps
    end
    
    add_column :products, :allow_registration_request, :boolean, null: false, default: false
    add_column :accounts, :registration_request_data_config, :jsonb, null: false, default: [
      {
        "name": "first_name",
        "type": "text",
        "label": { "fr": "Prénom", "en": "First Name" },
        "required": true
      },
      {
        "name": "last_name",
        "type": "text",
        "label": { "fr": "Nom", "en": "Last Name" },
        "required": true
      },
      {
        "name": "email",
        "type": "email",
        "label": { "fr": "Email", "en": "Email" },
        "required": true
      },
      {
        "name": "company_name",
        "type": "text",
        "label": { "fr": "Nom de l'entreprise", "en": "Company Name" },
        "required": false
      },
      {
        "name": "phone",
        "type": "tel",
        "label": { "fr": "Téléphone", "en": "Phone" },
        "required": false
      },
      {
        "name": "city",
        "type": "text",
        "label": { "fr": "Ville", "en": "City" },
        "required": false
      },
      {
        "name": "country",
        "type": "text",
        "label": { "fr": "Pays", "en": "Country" },
        "required": false
      },
      {
        "name": "line_1",
        "type": "text",
        "label": { "fr": "Adresse Ligne 1", "en": "Address Line 1" },
        "required": false
      },
      {
        "name": "line_2",
        "type": "text",
        "label": { "fr": "Adresse Ligne 2", "en": "Address Line 2" },
        "required": false
      },
      {
        "name": "postal_code",
        "type": "text",
        "label": { "fr": "Code Postal", "en": "Postal Code" },
        "required": false
      }
    ]
    
  end
end
