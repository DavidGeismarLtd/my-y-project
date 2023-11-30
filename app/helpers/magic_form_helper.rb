module MagicFormHelper
  def render_magic_form(_form, object = nil)
    render(
      partial: 'magic_forms/multi_step_form',
      locals: {
        object:,
        config: form_config
      }
    )
  end

  #  def magic_config_from_form(form, object_name = nil)
  #   # Make a deep copy of the form's config to avoid modifying the original config
  #   adapted_config = form.config.deep_dup

  #   adapted_config['steps'].each do |step|
  #     step_sections = step['sections'] || (step['fields'] ? [step] : [])
  #     step_sections.each do |section|
  #       section['fields']&.each do |field|
  #         # Adapt the field name based on whether object_name is provided
  #         field_name = field['name']
  #         field['name'] = object_name ? "#{object_name}[#{field_name}]" : "data[#{field_name}]"
  #       end
  #     end
  #   end

  #   adapted_config
  # end

  def form_config
    {
      'show_navigation' => 'horizontal',
      'show_completed_steps' => false,
      'steps' =>
        [{ 'name' => { 'en' => 'Account Email', 'fr' => 'Email du Compte' },
           'sections' =>
         [{ 'title' => { 'en' => 'Email Address', 'fr' => 'Adresse Email' },
            'fields' =>
            [{ 'name' => 'email',
               'type' => 'email',
               'label' => { 'en' => 'Email', 'fr' => 'E-mail' },
               'validations' => {
                 'async' => { endpoint: 'accounts/validate_email',
                              message: { 'en' => 'Email is already taken', 'fr' => "L'email est déjà pris" } },
                 'email' => {
                   'message' => {
                     'en' => 'Enter a valid email', 'fr' => 'Entrez un email valide'
                   }
                 },
                 'presence' => {
                   'message' => {
                     'en' => "Email can't be blank",
                     'fr' => "L'email ne peut pas être vide"
                   }
                 }
               } }],
            'description' => { 'en' => 'Provide your email address.', 'fr' => 'Fournissez votre adresse email.' } }],
           'description' => { 'en' => 'Enter the email for your account.',
                              'fr' => "Entrez l'email pour votre compte." } },
         { 'name' => { 'en' => 'Subdomain Configuration', 'fr' => 'Configuration du Sous-domaine' },
           'sections' =>
           [{ 'title' => { 'en' => 'Subdomain', 'fr' => 'Sous-domaine' },
              'fields' =>
              [{
                'name' => 'subdomain', 'type' => 'text', 'label' => { 'en' => 'Subdomain', 'fr' => 'Sous-domaine' },
                'validations' => {
                  'format' => {
                    'pattern' => '^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$',
                    'message' => { 'en' => 'Enter a valid subdomain', 'fr' => 'Entrez un sous-domaine valide' }
                  },
                  'async' => { endpoint: 'accounts/validate_subdomain',
                               message: { 'en' => 'Subdomain is already taken',
                                          'fr' => 'Le sous-domaine est déjà pris' } },
                  'presence' => {
                    'message' => {
                      'en' => "Subdomain can't be blank",
                      'fr' => 'Le sous-domaine ne peut pas être vide'
                    }
                  }
                }
              }],
              'description' => { 'en' => 'Choose a subdomain for your account.',
                                 'fr' => 'Choisissez un sous-domaine pour votre compte.' } }],
           'description' => { 'en' => 'Set up your subdomain.', 'fr' => 'Configurez votre sous-domaine.' } },
         { 'name' => { 'en' => 'Language Selection', 'fr' => 'Sélection de la Langue' },
           'sections' =>
           [{ 'title' => { 'en' => 'Default Language', 'fr' => 'Langue par Défaut' },
              'fields' =>
              [{ 'name' => 'default_language_code_x',
                 'type' => 'select',
                 'label' => { 'en' => 'Language', 'fr' => 'Langue' },
                 'options' => { 'en' => [%w[English en], %w[French fr], %w[Spanish es]],
                                'fr' => [%w[Anglais en], %w[Français fr], %w[Espagnol es]] },
                 'validations' => { 'presence' => { 'message' => { 'en' => "Language selection can't be blank",
                                                                   'fr' => 'La sélection de la langue ne peut pas être vide' } } } }],
              'description' => { 'en' => 'Choose the main language of your account.',
                                 'fr' => 'Choisissez la langue principale de votre compte.' } }],
           'description' => { 'en' => 'Select the main language for your account.',
                              'fr' => 'Sélectionnez la langue principale pour votre compte.' } },
         { 'name' => { 'en' => 'LMS Type Selection', 'fr' => 'Sélection du Type de LMS' },
           'sections' =>
           [{ 'title' => { 'en' => 'LMS Options', 'fr' => 'Options de LMS' },
              'fields' =>
              [{ 'name' => 'lms_type',
                 'type' => 'select',
                 'label' => { 'en' => 'LMS Type', 'fr' => 'Type de LMS' },
                 'options' => { 'en' => [%w[360Learning three_sixty_learning], ['Rise Up', 'rise_up']],
                                'fr' => [%w[360Learning three_sixty_learning], ['Rise Up', 'rise_up']] },
                 'validations' => { 'presence' => { 'message' => { 'en' => "LMS type selection can't be blank",
                                                                   'fr' => 'La sélection du type de LMS ne peut pas être vide' } } } }],
              'description' => { 'en' => 'Select your preferred LMS.', 'fr' => 'Sélectionnez votre LMS préféré.' } }],
           'description' => { 'en' => 'Choose the type of Learning Management System.',
                              'fr' => "Choisissez le type de système de gestion de l'apprentissage." } },
         { 'name' => { 'en' => 'Enterprise Features', 'fr' => "Fonctionnalités d'Entreprise" },
           'sections' =>
           [{ 'title' => { 'en' => 'Enterprise Features Activation', 'fr' => "Activation des Fonctionnalités d'Entreprise" },
              'fields' => [{ 'name' => 'enterprise_features', 'type' => 'checkbox',
                             'label' => { 'en' => 'Activate Enterprise Features', 'fr' => "Activer les Fonctionnalités d'Entreprise" } }],
              'description' => { 'en' => 'Choose whether to activate enterprise features.',
                                 'fr' => "Choisissez d'activer ou non les fonctionnalités d'entreprise." } }],
           'description' => { 'en' => 'Decide on enterprise features activation.',
                              'fr' => "Décidez de l'activation des fonctionnalités d'entreprise." } },
         { 'name' => { 'en' => 'Currency Selection', 'fr' => 'Sélection de la Devise' },
           'sections' =>
           [{ 'title' => { 'en' => 'Default Currency', 'fr' => 'Devise par Défaut' },
              'fields' =>
              [{ 'name' => 'default_currency_code_x',
                 'type' => 'select',
                 'label' => { 'en' => 'Currency', 'fr' => 'Devise' },
                 'options' => { 'en' => [%w[USD usd], %w[EUR eur], %w[GBP gbp]],
                                'fr' => [%w[USD usd], %w[EUR eur], %w[GBP gbp]] },
                 'validations' => { 'presence' => { 'message' => { 'en' => "Currency selection can't be blank",
                                                                   'fr' => 'La sélection de la devise ne peut pas être vide' } } } }],
              'description' => { 'en' => 'Select the default currency for transactions.',
                                 'fr' => 'Sélectionnez la devise par défaut pour les transactions.' } }],
           'description' => { 'en' => 'Choose your default currency.',
                              'fr' => 'Choisissez votre devise par défaut.' } }]
    }
  end

  def extract_async_validations(config, object_name = nil)
    async_validations = {}
    config['steps'].each do |step|
      step_sections = step['sections'] || (step['fields'] ? [step] : [])
      step_sections.each do |section|
        section['fields']&.each do |field|
          if field['validations']&.key?('async')
            field_name = if object_name
                           "#{object_name}[#{field['name']}]"
                         else
                           "data[#{field['name']}]"
                         end
            # Extract only async validations
            async_validations[field_name] = field['validations']['async']
          end
        end
      end
    end
    async_validations
  end

  def extract_validations(config, object_name = nil)
    validations = {}
    config['steps'].each do |step|
      step_sections = step['sections'] || (step['fields'] ? [step] : [])
      step_sections.each do |section|
        section['fields']&.each do |field|
          # Extract the field name and required status
          field_name = if object_name
                         "#{object_name}[#{field['name']}]"
                       else
                         "data[#{field['name']}]"
                       end
          # Exclude async validations from the validate.js validations object
          if field['validations']
            field_validations = field['validations'].reject { |key, _| key == 'async' }
            validations[field_name] = field_validations unless field_validations.empty?
          end
        end
      end
    end
    validations
  end

  def user_value(field_name)
    current_user.send(field_name) if current_user.respond_to?(field_name)
  end

  private

  def build_validation(field, object_name)
    field_name = "data[#{field['name']}]"
    field_name = "#{object_name}[#{field_name}]" if object_name

    validations[field_name] = field['validations'] if field['validations']
  end
end
