# app/controllers/registration_requests_controller.rb
class RegistrationRequestsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[new create]

  def new
    unless current_user
      store_user_location!
      redirect_to identify_user_path
    end
    @form_config = current_tenant.registration_request_data_config
  end

  # def registration_form_config
  #   {
  #     'show_completed_steps' => true,
  #     'steps' => [
  #       {
  #         'name' => { 'en' => 'Form Step', 'fr' => 'Étape du Formulaire' },
  #         'description' => { 'en' => 'Please fill in the form.', 'fr' => 'Veuillez remplir le formulaire.' },
  #         'sections' => [
  #           {
  #             'title' => { 'en' => 'Personal Information', 'fr' => 'Informations Personnelles' },
  #             'description' => { 'en' => 'Enter your personal information.',
  #                                'fr' => 'Entrez vos informations personnelles.' },
  #             'fields' => [
  #               { 'name' => 'first_name', 'type' => 'text', 'label' => { 'en' => 'First Name', 'fr' => 'Prénom' },
  #                 'validations' => { presence: { message: "First name can't be blank" } } },
  #               { 'name' => 'last_name', 'type' => 'text', 'label' => { 'en' => 'Last Name', 'fr' => 'Nom de Famille' },
  #                 'validations' => { presence: { message: "Last name can't be blank" } } },
  #               { 'name' => 'phone_number', 'type' => 'tel', 'label' => { 'en' => 'Phone Number', 'fr' => 'Numéro de Téléphone' },
  #                 'validations' => { format: { pattern: '\\d+', message: 'Enter a valid phone number' } } },
  #               { 'name' => 'email', 'type' => 'email', 'label' => { 'en' => 'Email', 'fr' => 'E-mail' },
  #                 'validations' => { email: { message: 'Enter a valid email' }, presence: { message: "Email can't be blank" } } }
  #             ]
  #           },
  #           {
  #             'title' => { 'en' => 'Company Information', 'fr' => 'Informations sur l\'Entreprise' },
  #             'description' => { 'en' => 'Enter your company information.',
  #                                'fr' => 'Entrez les informations de votre entreprise.' },
  #             'fields' => [
  #               { 'name' => 'company_name', 'type' => 'text', 'label' => { 'en' => 'Company Name', 'fr' => 'Nom de l\'Entreprise' },
  #                 'validations' => { presence: { message: "Company name can't be blank" } } },
  #               { 'name' => 'tax_number', 'type' => 'text', 'label' => { 'en' => 'Tax Number', 'fr' => 'Numéro de Taxe' },
  #                 'validations' => { presence: { message: "Tax number can't be blank" } } }
  #             ]
  #           },
  #           {
  #             'title' => { 'en' => 'Address', 'fr' => 'Adresse' },
  #             'description' => { 'en' => 'Enter your address details.',
  #                                'fr' => 'Entrez les détails de votre adresse.' },
  #             'fields' => [
  #               { 'name' => 'city', 'type' => 'text', 'label' => { 'en' => 'City', 'fr' => 'Ville' },
  #                 'validations' => { presence: { message: "City can't be blank" } } },
  #               { 'name' => 'country', 'type' => 'text', 'label' => { 'en' => 'Country', 'fr' => 'Pays' },
  #                 'validations' => { presence: { message: "Country can't be blank" } } },
  #               { 'name' => 'line_1', 'type' => 'text', 'label' => { 'en' => 'Address Line 1', 'fr' => 'Adresse Ligne 1' },
  #                 'validations' => { presence: { message: "Address Line 1 can't be blank" } } },
  #               { 'name' => 'line_2', 'type' => 'text',
  #                 'label' => { 'en' => 'Address Line 2', 'fr' => 'Adresse Ligne 2' } },
  #               { 'name' => 'zip_code', 'type' => 'text', 'label' => { 'en' => 'Zip Code', 'fr' => 'Code Postal' },
  #                 'validations' => { format: { pattern: '\\d+', message: 'Enter a valid zip code' } } }
  #             ]
  #           },
  #           {
  #             'title' => { 'en' => 'Choose Items', 'fr' => 'Choisissez des Articles' },
  #             'description' => { 'en' => 'Select the items you wish to include.',
  #                                'fr' => 'Sélectionnez les articles que vous souhaitez inclure.' },
  #             'partial' => 'line_items_form'
  #           }
  #         ]
  #       }
  #     ]
  #   }
  # end

  # def isolated_steps_config
  #   {
  #     'save_to_form_results' => true,
  #     'show_completed_steps' => true,
  #     'show_navigation' => true,
  #     'steps' => [
  #       {
  #         save_on_step_completion: true,
  #         'name' => { 'en' => 'Personal Information', 'fr' => 'Informations Personnelles' },
  #         'description' => { 'en' => 'Enter your personal information.',
  #                            'fr' => 'Entrez vos informations personnelles.' },
  #         'sections' => [
  #           {
  #             'fields' => [
  #               {
  #                 'name' => 'first_name',
  #                 'type' => 'text',
  #                 'label' => { 'en' => 'First Name', 'fr' => 'Prénom' },
  #                 'validations' => {
  #                   presence: {
  #                     'en' => "First name can't be blank",
  #                     'fr' => 'Le prénom ne peut pas être vide'
  #                   }
  #                 }
  #               },
  #               {
  #                 'name' => 'last_name',
  #                 'type' => 'text',
  #                 'label' => { 'en' => 'Last Name', 'fr' => 'Nom de Famille' },
  #                 'validations' => {
  #                   presence: {
  #                     'en' => "Last name can't be blank",
  #                     'fr' => 'Le nom de famille ne peut pas être vide'
  #                   }
  #                 }
  #               }
  #             ]
  #           }
  #         ]
  #       },
  #       {
  #         save_on_step_completion: true,
  #         'name' => { 'en' => 'Contact Details', 'fr' => 'Coordonnées' },
  #         'description' => { 'en' => 'Provide your contact details.', 'fr' => 'Fournissez vos coordonnées.' },
  #         'sections' => [
  #           {
  #             'fields' => [
  #               {
  #                 'name' => 'email',
  #                 'type' => 'email',
  #                 'label' => { 'en' => 'Email', 'fr' => 'E-mail' },
  #                 'validations' => {
  #                   email: {
  #                     'en' => 'Enter a valid email',
  #                     'fr' => 'Entrez un email valide'
  #                   },
  #                   presence: {
  #                     'en' => "Email can't be blank",
  #                     'fr' => "L'email ne peut pas être vide"
  #                   }
  #                 }
  #               },
  #               {
  #                 'name' => 'phone',
  #                 'type' => 'tel',
  #                 'label' => { 'en' => 'Phone Number', 'fr' => 'Numéro de Téléphone' },
  #                 'validations' => {
  #                   format: {
  #                     'en' => 'Enter a valid phone number',
  #                     'fr' => 'Entrez un numéro de téléphone valide',
  #                     pattern: '\\d+'
  #                   }
  #                 }
  #               }
  #             ]
  #           }
  #         ]
  #       },
  #       {
  #         save_on_step_completion: true,
  #         'name' => { 'en' => 'Address', 'fr' => 'Adresse' },
  #         'description' => { 'en' => 'Enter your address details.', 'fr' => 'Entrez les détails de votre adresse.' },
  #         'sections' => [
  #           {
  #             'fields' => [
  #               {
  #                 'name' => 'street_address',
  #                 'type' => 'text',
  #                 'label' => { 'en' => 'Street Address', 'fr' => 'Adresse de Rue' },
  #                 'validations' => {
  #                   presence: {
  #                     'en' => "Street address can't be blank",
  #                     'fr' => "L'adresse de rue ne peut pas être vide"
  #                   }
  #                 }
  #               },
  #               {
  #                 'name' => 'city',
  #                 'type' => 'text',
  #                 'label' => { 'en' => 'City', 'fr' => 'Ville' },
  #                 'validations' => {
  #                   presence: {
  #                     'en' => "City can't be blank",
  #                     'fr' => 'La ville ne peut pas être vide'
  #                   }
  #                 }
  #               },
  #               {
  #                 'name' => 'zip_code',
  #                 'type' => 'text',
  #                 'label' => { 'en' => 'Zip Code', 'fr' => 'Code Postal' },
  #                 'validations' => {
  #                   format: {
  #                     'en' => 'Enter a valid zip code',
  #                     'fr' => 'Entrez un code postal valide',
  #                     pattern: '\\d+'
  #                   }
  #                 }
  #               }
  #             ]
  #           }
  #         ]
  #       }
  #       # ... add additional steps as needed
  #     ]
  #   }
  # end

  # def progressive_reveal_config
  #   {
  #     'show_completed_steps' => true,
  #     'show_navigation' => 'vertical',
  #     'steps' => [
  #       {
  #         'name' => { 'en' => 'Account Setup', 'fr' => 'Configuration du Compte' },
  #         'description' => 'Create your account.',
  #         'sections' => [
  #           {
  #             # 'title' => { 'en' => 'User Credentials', 'fr' => 'Identifiants Utilisateur' },
  #             # 'description' => { 'en' => 'Enter your username and password.', 'fr' => 'Entrez votre nom d\'utilisateur et votre mot de passe.' },
  #             'fields' => [
  #               { 'name' => 'username', 'type' => 'text',
  #                 'label' => { 'en' => 'Username', 'fr' => 'Nom d\'Utilisateur' }, 'required' => true },
  #               { 'name' => 'password', 'type' => 'password',
  #                 'label' => { 'en' => 'Password', 'fr' => 'Mot de Passe' }, 'required' => true }
  #             ]
  #           }
  #         ]
  #       },
  #       {
  #         'name' => { 'en' => 'Preferences', 'fr' => 'Préférences' },
  #         'description' => 'Set your preferences.',
  #         'sections' => [
  #           {
  #             # 'title' => { 'en' => 'Subscription Options', 'fr' => 'Options d\'Abonnement' },
  #             # 'description' => { 'en' => 'Choose your subscription preferences.', 'fr' => 'Choisissez vos préférences d\'abonnement.' },
  #             'fields' => [
  #               { 'name' => 'newsletter', 'type' => 'checkbox',
  #                 'label' => { 'en' => 'Subscribe to Newsletter', 'fr' => 'S\'abonner à la Newsletter' } },
  #               { 'name' => 'notifications', 'type' => 'checkbox',
  #                 'label' => { 'en' => 'Enable Notifications', 'fr' => 'Activer les Notifications' } }
  #             ]
  #           }
  #         ]
  #       },
  #       {
  #         'name' => { 'en' => 'Confirmation', 'fr' => 'Confirmation' },
  #         'description' => 'Confirm your settings.',
  #         'sections' => [
  #           {
  #             # 'title' => { 'en' => 'Final Agreement', 'fr' => 'Accord Final' },
  #             # 'description' => { 'en' => 'Agree to terms and conditions.', 'fr' => 'Acceptez les termes et conditions.' },
  #             'fields' => [
  #               { 'name' => 'terms', 'type' => 'checkbox',
  #                 'label' => { 'en' => 'Agree to Terms', 'fr' => 'Accepter les Conditions' }, 'required' => true },
  #               { 'name' => 'privacy', 'type' => 'checkbox',
  #                 'label' => { 'en' => 'Agree to Privacy Policy', 'fr' => 'Accepter la Politique de Confidentialité' }, 'required' => true }
  #             ]
  #           }
  #         ]
  #       }
  #     ]
  #   }
  # end

  def identify_user_path
    if current_tenant.has_enterprise_features
      return select_account_path({ checkout_mode: 'registration_request',
                                   checkout_type: 'direct' })
    end

    new_user_registration_path({ checkout_mode: 'registration_request', checkout_type: 'direct' })
  end

  def create
    @registration_request = RegistrationRequest.new(registration_request_params)
    @registration_request.user = current_user
    @registration_request.account = current_account
    @registration_request.organization = current_user.organization if current_user.respond_to?(:organization)
    # add user to registration
    if @registration_request.save
      flash[:notice] = 'Registration request submitted successfully'
      # send an email to both the user and the account owner
      # RegistrationRequestMailer.with(registration_request: @registration_request).acknowledge_request.deliver
      # RegistrationRequestMailer.with(registration_request: @registration_request).notify_account_owner.deliver
      redirect_to profile_path
      # handle success
    else
      # show errors
      flash[:error] = @registration_request.errors.full_messages.join(', ')
      @form_config = current_tenant.registration_request_data_config
      render :new
      # handle failure
    end
  end

  private

  def registration_request_params
    params.require(:registration_request).permit(
      :account_id, :user_id, data: {},
                             line_items_attributes: %i[id _destroy product_id quantity],
                             line_items: %i[id _destroy product_id quantity]
    )
    # Modify this to handle nested attributes or special field types as needed
  end
end
