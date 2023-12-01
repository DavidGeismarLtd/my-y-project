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
    add_column :accounts, :registration_request_data_config, :jsonb, null: false, default:    {
      'show_completed_steps' => true,
      'steps' => [
        {
          'name' => { 'en' => 'Form Step', 'fr' => 'Étape du Formulaire' },
          'description' => { 'en' => 'Please fill in the form.', 'fr' => 'Veuillez remplir le formulaire.' },
          'sections' => [
            {
              'title' => { 'en' => 'Personal Information', 'fr' => 'Informations Personnelles' },
              'description' => { 'en' => 'Enter your personal information.', 'fr' => 'Entrez vos informations personnelles.' },
              'fields' => [
                { 'name' => 'data[first_name]', 'type' => 'text', 'label' => { 'en' => 'First Name', 'fr' => 'Prénom' }, 
                  'validations' => { presence: { message: "First name can't be blank" } } },
                { 'name' => 'data[last_name]', 'type' => 'text', 'label' => { 'en' => 'Last Name', 'fr' => 'Nom de Famille' }, 
                  'validations' => { presence: { message: "Last name can't be blank" } } },
                { 'name' => 'data[phone_number]', 'type' => 'tel', 'label' => { 'en' => 'Phone Number', 'fr' => 'Numéro de Téléphone' }, 
                  'validations' => { format: { pattern: "\\d+", message: "Enter a valid phone number" } } },
                { 'name' => 'data[email]', 'type' => 'email', 'label' => { 'en' => 'Email', 'fr' => 'E-mail' }, 
                  'validations' => { email: { message: "Enter a valid email" }, presence: { message: "Email can't be blank" } } }
              ]
            },
            {
              'title' => { 'en' => 'Company Information', 'fr' => 'Informations sur l\'Entreprise' },
              'description' => { 'en' => 'Enter your company information.', 'fr' => 'Entrez les informations de votre entreprise.' },
              'fields' => [
                { 'name' => 'data[company_name]', 'type' => 'text', 'label' => { 'en' => 'Company Name', 'fr' => 'Nom de l\'Entreprise' }, 
                  'validations' => { presence: { message: "Company name can't be blank" } } },
                { 'name' => 'data[tax_number]', 'type' => 'text', 'label' => { 'en' => 'Tax Number', 'fr' => 'Numéro de Taxe' }, 
                  'validations' => { presence: { message: "Tax number can't be blank" } } }
              ]
            },
            {
              'title' => { 'en' => 'Address', 'fr' => 'Adresse' },
              'description' => { 'en' => 'Enter your address details.', 'fr' => 'Entrez les détails de votre adresse.' },
              'fields' => [
                { 'name' => 'data[city]', 'type' => 'text', 'label' => { 'en' => 'City', 'fr' => 'Ville' }, 
                  'validations' => { presence: { message: "City can't be blank" } } },
                { 'name' => 'data[country]', 'type' => 'text', 'label' => { 'en' => 'Country', 'fr' => 'Pays' }, 
                  'validations' => { presence: { message: "Country can't be blank" } } },
                { 'name' => 'data[line_1]', 'type' => 'text', 'label' => { 'en' => 'Address Line 1', 'fr' => 'Adresse Ligne 1' }, 
                  'validations' => { presence: { message: "Address Line 1 can't be blank" } } },
                { 'name' => 'data[line_2]', 'type' => 'text', 'label' => { 'en' => 'Address Line 2', 'fr' => 'Adresse Ligne 2' } },
                { 'name' => 'data[zip_code]', 'type' => 'text', 'label' => { 'en' => 'Zip Code', 'fr' => 'Code Postal' }, 
                  'validations' => { format: { pattern: "\\d+", message: "Enter a valid zip code" } } }
              ]
            },
            {
              'title' => { 'en' => 'Choose Items', 'fr' => 'Choisissez des Articles' },
              'description' => { 'en' => 'Select the items you wish to include.', 'fr' => 'Sélectionnez les articles que vous souhaitez inclure.' },
              'partial' => 'line_items_form'
            }
          ]
        }
      ]
    }
  end
end