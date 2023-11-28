# app/controllers/registration_requests_controller.rb
class RegistrationRequestsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[new create]

  def new
    @hide_header = true
    unless current_user
      store_user_location!
      redirect_to identify_user_path
    end
    @form_config = isolated_steps_config
  end

  def isolated_steps_config
    # Rails configuration object with validations
    isolated_steps_config = {
      'step_behavior' => 'isolated_steps',
      'show_navigation' => true,
      'steps' => [
        {
          'name' => { 'en' => 'Personal Information', 'fr' => 'Informations Personnelles' },
          'description' => 'Enter your personal information.',
          'sections' => [
            {
              'fields' => [
                { 'name' => 'first_name', 'type' => 'text', 'label' => { 'en' => 'First Name', 'fr' => 'Prénom' },
                  'validations' => { presence: { message: "First name can't be blank" } } },
                { 'name' => 'last_name', 'type' => 'text', 'label' => { 'en' => 'Last Name', 'fr' => 'Nom de Famille' },
                  'validations' => { presence: { message: "Last name can't be blank" } } }
              ]
            }
          ]
        },
        {
          'name' => { 'en' => 'Contact Details', 'fr' => 'Coordonnées' },
          'description' => 'Provide your contact details.',
          'sections' => [
            {
              'fields' => [
                { 'name' => 'email', 'type' => 'email', 'label' => { 'en' => 'Email', 'fr' => 'E-mail' },
                  'validations' => { email: { message: 'Enter a valid email' }, presence: { message: "Email can't be blank" } } },
                { 'name' => 'phone', 'type' => 'tel', 'label' => { 'en' => 'Phone Number', 'fr' => 'Numéro de Téléphone' },
                  'validations' => { format: { pattern: '\\d+', message: 'Enter a valid phone number' } } }
              ]
            }
          ]
        },
        {
          'name' => { 'en' => 'Address', 'fr' => 'Adresse' },
          'description' => 'Enter your address details.',
          'sections' => [
            {
              'fields' => [
                { 'name' => 'street_address', 'type' => 'text', 'label' => { 'en' => 'Street Address', 'fr' => 'Adresse de Rue' },
                  'validations' => { presence: { message: "Street address can't be blank" } } },
                { 'name' => 'city', 'type' => 'text', 'label' => { 'en' => 'City', 'fr' => 'Ville' },
                  'validations' => { presence: { message: "City can't be blank" } } },
                { 'name' => 'zip_code', 'type' => 'text', 'label' => { 'en' => 'Zip Code', 'fr' => 'Code Postal' },
                  'validations' => { format: { pattern: '\\d+', message: 'Enter a valid zip code' } } }
              ]
            }
          ]
        }
      ]
    }
  end

  def progressive_reveal_config
    {
      'show_completed_steps' => true,
      'show_navigation' => 'vertical',
      'steps' => [
        {
          'name' => { 'en' => 'Account Setup', 'fr' => 'Configuration du Compte' },
          'description' => 'Create your account.',
          'sections' => [
            {
              # 'title' => { 'en' => 'User Credentials', 'fr' => 'Identifiants Utilisateur' },
              # 'description' => { 'en' => 'Enter your username and password.', 'fr' => 'Entrez votre nom d\'utilisateur et votre mot de passe.' },
              'fields' => [
                { 'name' => 'username', 'type' => 'text',
                  'label' => { 'en' => 'Username', 'fr' => 'Nom d\'Utilisateur' }, 'required' => true },
                { 'name' => 'password', 'type' => 'password',
                  'label' => { 'en' => 'Password', 'fr' => 'Mot de Passe' }, 'required' => true }
              ]
            }
          ]
        },
        {
          'name' => { 'en' => 'Preferences', 'fr' => 'Préférences' },
          'description' => 'Set your preferences.',
          'sections' => [
            {
              # 'title' => { 'en' => 'Subscription Options', 'fr' => 'Options d\'Abonnement' },
              # 'description' => { 'en' => 'Choose your subscription preferences.', 'fr' => 'Choisissez vos préférences d\'abonnement.' },
              'fields' => [
                { 'name' => 'newsletter', 'type' => 'checkbox',
                  'label' => { 'en' => 'Subscribe to Newsletter', 'fr' => 'S\'abonner à la Newsletter' } },
                { 'name' => 'notifications', 'type' => 'checkbox',
                  'label' => { 'en' => 'Enable Notifications', 'fr' => 'Activer les Notifications' } }
              ]
            }
          ]
        },
        {
          'name' => { 'en' => 'Confirmation', 'fr' => 'Confirmation' },
          'description' => 'Confirm your settings.',
          'sections' => [
            {
              # 'title' => { 'en' => 'Final Agreement', 'fr' => 'Accord Final' },
              # 'description' => { 'en' => 'Agree to terms and conditions.', 'fr' => 'Acceptez les termes et conditions.' },
              'fields' => [
                { 'name' => 'terms', 'type' => 'checkbox',
                  'label' => { 'en' => 'Agree to Terms', 'fr' => 'Accepter les Conditions' }, 'required' => true },
                { 'name' => 'privacy', 'type' => 'checkbox',
                  'label' => { 'en' => 'Agree to Privacy Policy', 'fr' => 'Accepter la Politique de Confidentialité' }, 'required' => true }
              ]
            }
          ]
        }
      ]
    }
  end

  def identify_user_path
    return select_account_path({ checkout_type: 'registration_request' }) if current_tenant.has_enterprise_features

    new_user_registration_path({ checkout_type: 'registration_request' })
  end

  def create
    @registration_request = RegistrationRequest.new(registration_request_params)
    @registration_request.user = current_user
    @registration_request.account = current_account
    @registration_request.organization = current_user.organization if current_user.respond_to?(:organization)
    # add user to registration
    if @registration_request.save
      flash[:notice] = 'Registration request submitted successfully'
      redirect_to profile_path
      # handle success
    else
      # show errors
      @hide_header = true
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
