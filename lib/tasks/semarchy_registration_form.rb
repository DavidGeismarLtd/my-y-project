# {
#   'styles' => {
#     'step-indicator-active-color' => '#FF6933',
#     'step-indicator-active-border-color' => '#FF6933',
#     'progress_bar_fill_color' => '#FF6933',
#     'success_color' => '#FF6933',
#     'error_color' => '#FF6933',
#     'navigation_next_bg_color' => '#FF6933',
#     'navigation_next_border_radius' => '0.5rem',
#     'navigation_next_color' => '#F44B02',
#     'navigation_previous_bg_color' => '#F44B02',
#     'navigation_previous_border_radius' => '0.5rem',
#     'navigation_previous_color' => '#FF6933',
#     'navigation_next_border_color' => '#FF6933',
#     'navigation_previous_border_color' => '#FF6933',
#     'navigation_submit_bg_color' => '#013B72',
#     'navigation_submit_border_radius' => '0.5rem',
#     'navigation_submit_color' => 'white'
#   },
#   'show_completed_steps' => true,
#   'steps' => [
#     {
#       'name' => { 'en' => 'Form Step', 'fr' => 'Étape du Formulaire' },
#       'description' => { 'en' => 'Please fill in the form.', 'fr' => 'Veuillez remplir le formulaire.' },
#       'sections' => [
#         {
#           'title' => { 'en' => 'Company Information', 'fr' => 'Informations sur l\'Entreprise' },
#           'description' => { 'en' => 'Enter your company information.', 'fr' => 'Entrez les informations de votre entreprise.' },
#           'fields' => [
#             { 'name' => 'data[company_name]', 'type' => 'text', 'label' => { 'en' => 'Company Name', 'fr' => 'Nom de l\'Entreprise' }, 
#               'validations' => { presence: { message: "Company name can't be blank" } } }
#           ]
#         },
#         {
#           'title' => { 'en' => 'Address', 'fr' => 'Adresse' },
#           'description' => { 'en' => 'Enter your address details.', 'fr' => 'Entrez les détails de votre adresse.' },
#           'fields' => [
#             { 'name' => 'data[city]', 'type' => 'text', 'label' => { 'en' => 'City', 'fr' => 'Ville' }, 
#               'validations' => { presence: { message: "City can't be blank" } } },
#             { 'name' => 'data[country]', 'type' => 'text', 'label' => { 'en' => 'Country', 'fr' => 'Pays' }, 
#               'validations' => { presence: { message: "Country can't be blank" } } },
#             { 'name' => 'data[line_1]', 'type' => 'text', 'label' => { 'en' => 'Address Line 1', 'fr' => 'Adresse Ligne 1' }, 
#               'validations' => { presence: { message: "Address Line 1 can't be blank" } } },
#             { 'name' => 'data[line_2]', 'type' => 'text', 'label' => { 'en' => 'Address Line 2', 'fr' => 'Adresse Ligne 2' } },
#             { 'name' => 'data[zip_code]', 'type' => 'text', 'label' => { 'en' => 'Zip Code', 'fr' => 'Code Postal' }, 
#               'validations' => { format: { pattern: "\\d+", message: "Enter a valid zip code" } } }
#           ]
#         },
#         {
#           'title' => { 'en' => 'Administrative Contact', 'fr' => 'Contact Administratif' },
#           'description' => { 'en' => 'Please fill the information of the administrative contact who will validate the registration', 'fr' => "Veuillez entrer les informations du contact administratif qui validera l'inscription" },
#           'fields' => [
#             { 'name' => 'data[first_name]', 'type' => 'text', 'label' => { 'en' => 'First Name', 'fr' => 'Prénom' }, 
#               'validations' => { presence: { message: "First name can't be blank" } } },
#             { 'name' => 'data[last_name]', 'type' => 'text', 'label' => { 'en' => 'Last Name', 'fr' => 'Nom de Famille' }, 
#               'validations' => { presence: { message: "Last name can't be blank" } } },
#             { 'name' => 'data[phone_number]', 'type' => 'tel', 'label' => { 'en' => 'Phone Number', 'fr' => 'Numéro de Téléphone' }, 
#               'validations' => { format: { pattern: "\\d+", message: "Enter a valid phone number" } } },
#             { 'name' => 'data[email]', 'type' => 'email', 'label' => { 'en' => 'Email', 'fr' => 'E-mail' }, 
#               'validations' => { email: { message: "Enter a valid email" }, presence: { message: "Email can't be blank" } } }
#           ]
#         },
#         {
#           'title' => { 'en' => "Learner's Informations", 'fr' => "Informations de l'apprenant" },
#           'description' => { 'en' => 'Please fill the information of the administrative contact who will validate the registration', 'fr' => "Veuillez entrer les informations du contact administratif qui validera l'inscription" },
#           'fields' => [
#             { 'name' => 'data[learner_first_name]', 'type' => 'text', 'label' => { 'en' => "Learner's First Name", 'fr' => "Prénom de l'apprenant" }, 
#               'validations' => { presence: { message: "Learner First name can't be blank" } } },
#             { 'name' => 'data[learner_last_name]', 'type' => 'text', 'label' => { 'en' => "Learner's Last Name", 'fr' => "Nom de Famille de l'apprenant" }, 
#               'validations' => { presence: { message: "Learner Last name can't be blank" } } },
#             { 'name' => 'data[learner_country]', 'type' => 'text', 'label' => { 'en' => "Learner's Country", 'fr' => "Pays de l'apprenant" }, 
#               'validations' => { presence: { message: "Learner country can't be blank" } } },
#             { 'name' => 'data[learner_email]', 'type' => 'email', 'label' => { 'en' => "Learner's Email", 'fr' => 'E-mail' }, 
#               'validations' => { email: { message: "Enter a valid email" }, presence: { message: "Email can't be blank" } } }
#           ]
#         },
#         {
#           'title' => { 'en' => 'Extra Informations', 'fr' => 'Informations complémentaires' },
#           'description' => { 'en' => 'Please fill the extra information', 'fr' => "Veuillez entrer les informations complémentaires" },
#           'fields' => [
#             { 'name' => 'data[bundle_number]', 'type' => 'text', 'label' => { 'en' => 'Bundle number', 'fr' => 'Numéro de bundle' }, 
#             'validations' => { presence: { message: "Bundle number can't be blank" } } },
#             { 'name' => 'data[time_zone]', 'type' => 'select', 'label' => { 'en' => 'Time Zone', 'fr' => 'Fuseau Horaire', 'options' => { 'en' => { 'Eastern Time (US & Canada)' => 'Eastern Time (US & Canada)', 'Central Time (US & Canada)' => 'Central Time (US & Canada)', 'Mountain Time (US & Canada)' => 'Mountain Time (US & Canada)', 'Pacific Time (US & Canada)' => 'Pacific Time (US & Canada)' }, 'fr' => { 'Eastern Time (US & Canada)' => 'Eastern Time (US & Canada)', 'Central Time (US & Canada)' => 'Central Time (US & Canada)', 'Mountain Time (US & Canada)' => 'Mountain Time (US & Canada)', 'Pacific Time (US & Canada)' => 'Pacific Time (US & Canada)' } } },
#             { 'name' => 'data[comment]', 'type' => 'textarea', 'label' => { 'en' => 'Comment', 'fr' => 'Commentaire' } }
#         }
#         {
#           'title' => { 'en' => 'Choose Items', 'fr' => 'Choisissez des Articles' },
#           'description' => { 'en' => 'Select the items you wish to include.', 'fr' => 'Sélectionnez les articles que vous souhaitez inclure.' },
#           'partial' => 'line_items_form'
#         }
#       ]
#     }
#   ]
# }