module MagicFormHelper
  def render_magic_form(config, object = nil, theme = 'original')
    theme =
      render(
        partial: "magic_forms/themes/#{theme}/multi_step_form",
        locals: {
          object:,
          config:
        }
      )
  end

  def field_contains_error(field_config, errors)
    return false unless errors

    field_name = field_config['name']
    errors.to_hash.key?(field_name.to_sym)
  end

  def step_includes_error?(step_config, errors)
    return false unless errors

    return false unless step_config['sections']

    step_config['sections'].any? do |section|
      return false unless section['fields']

      section['fields'].any? do |field|
        field_name = field['name']

        return true if errors.to_hash.key?(field_name.to_sym)
      end
    end
  end

  def magic_form_wrapper_classes(config)
    return 'grid-cols-1' unless config['show_navigation']

    config['show_navigation']['position'] == 'vertical' ? 'grid-cols-3' : 'grid-cols-1'
  end

  def magic_form_navigation_classes(config)
    return 'col-span-1' unless config['show_navigation']

    config['show_navigation']['position'] == 'vertical' ? 'col-span-2' : 'col-span-1'
  end

  def navigation_classes(config); end

  def magic_config_from_form(form, object_name = nil)
    # Make a deep copy of the form's config to avoid modifying the original config
    adapted_config = form.config.deep_dup

    adapted_config['steps'].each do |step|
      step_sections = step['sections'] || (step['fields'] ? [step] : [])
      step_sections.each do |section|
        section['fields']&.each do |field|
          # Adapt the field name based on whether object_name is provided
          field_name = field['name']
          field['name'] = object_name ? "#{object_name}[#{field_name}]" : "data[#{field_name}]"
        end
      end
    end

    adapted_config
  end

  # def form_config
  #   {
  #     'progress_bar' => true,
  #     'initialValuesFromParams' => true,
  #     'skipStepWithPrefilledParams' => true,
  #     'styles' => {
  #       'step-indicator-active-color' => '#FF6933',
  #       'step-indicator-active-border-color' => '#FF6933',
  #       'progress_bar_fill_color' => '#FF6933',
  #       'success_color' => '#FF6933',
  #       'error_color' => '#FF6933',
  #       'navigation_next_bg_color' => '#FF6933',
  #       'navigation_next_border_radius' => '0.5rem',
  #       'navigation_next_color' => '#FFFFFF',
  #       'navigation_previous_bg_color' => '#FFFFFF',
  #       'navigation_previous_border_radius' => '0.5rem',
  #       'navigation_previous_color' => '#FF6933',
  #       'navigation_next_border_color' => '#FF6933',
  #       'navigation_previous_border_color' => '#FF6933',
  #       'navigation_submit_bg_color' => '#FF6933',
  #       'navigation_submit_border_radius' => '0.5rem',
  #       'navigation_submit_color' => '#FFFFFF'
  #     },
  #     'show_completed_steps' => false,
  #     'save_to_form_results' => true,
  #     'steps' => [
  #       {
  #         'name' => {
  #           'en' => 'Ready to start ?', 'fr' => 'Prêt à commencer ?'
  #         },
  #         'description' => {
  #           'en' => "We'll help you get set up based on your business needs.",
  #           'fr' => 'Nous vous aiderons à vous mettre en place en fonction de vos besoins commerciaux.'
  #         },
  #         'save_on_step_completion' => true,
  #         'sections' => [{
  #           'span' => '1',
  #           'title' => {
  #             'en' => "Let's get started. We'll set up your account in a few steps. Ready ?", 'fr' => 'Nous allons vous aider à mettre en place votre site en quelques étapes. Prêt à commencer ?'
  #           }
  #         }]
  #       },
  #       {
  #         'name' => {
  #           'en' => 'Account Email', 'fr' => 'Email du Compte'
  #         },
  #         'save_on_step_completion' => true,
  #         'sections' => [{
  #           'span' => '1',
  #           'title' => {
  #             'en' => 'Email Address', 'fr' => 'Veuillez renseigner votre adresse Email'
  #           },
  #           'description' => {
  #             'en' => 'Provide your email address.', 'fr' => "Il s'agit de l'addresse email qui sera associé à votre compte."
  #           },
  #           'fields' => [{
  #             'span' => '6',
  #             'name' => 'email',
  #             'type' => 'email',
  #             'validations' => {
  #               'async' => {
  #                 endpoint: 'accounts/validate_email',
  #                 message: {
  #                   'en' => 'Email is already taken',
  #                   'fr' => "L'email est déjà pris"
  #                 }
  #               },
  #               'email' => {
  #                 'message' => {
  #                   'en' => 'Enter a valid email', 'fr' => 'Entrez un email valide'
  #                 }
  #               },
  #               'presence' => {
  #                 'message' => {
  #                   'en' => "Email can't be blank",
  #                   'fr' => "L'email ne peut pas être vide"
  #                 }
  #               }
  #             }
  #           }]
  #         }],
  #         'description' => {
  #           'en' => 'Enter the email for your account.',
  #           'fr' => "Entrez l'email pour votre compte."
  #         }
  #       },
  #       {
  #         'name' => {
  #           'en' => 'Subdomain Configuration', 'fr' => 'Configuration du Sous-domaine'
  #         },
  #         'save_on_step_completion' => true,
  #         'sections' => [{
  #           'span' => '1',
  #           'title' => {
  #             'en' => 'Choose your Subdomain', 'fr' => 'Choisissez votre sous-domaine'
  #           },
  #           'fields' => [{
  #             'span' => '6',
  #             'name' => 'subdomain',
  #             'type' => 'text',
  #             'validations' => {
  #               'format' => {
  #                 'pattern' => '^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$',
  #                 'message' => {
  #                   'en' => 'Enter a valid subdomain', 'fr' => 'Entrez un sous-domaine valide'
  #                 }
  #               },
  #               'async' => {
  #                 endpoint: 'accounts/validate_subdomain',
  #                 message: {
  #                   'en' => 'Subdomain is already taken',
  #                   'fr' => 'Le sous-domaine est déjà pris'
  #                 }
  #               },
  #               'presence' => {
  #                 'message' => {
  #                   'en' => "Subdomain can't be blank",
  #                   'fr' => 'Le sous-domaine ne peut pas être vide'
  #                 }
  #               }
  #             }
  #           }],
  #           'description' => {
  #             'en' => 'This is the subdomain on which your site will be deployed. For example: myshop.yunoo.io. You will be able to deploy your site on your own domain name later.',
  #             'fr' => "Il s'agit du sous-domaine sur lequel votre site sera déployé. Par ex: maboutique. Vous pourrez par la suite déployer votre site sur votre propre nom de domaine."
  #           }
  #         }],
  #         'description' => {
  #           'en' => 'Set up your subdomain.', 'fr' => 'Configurez votre sous-domaine.'
  #         }
  #       },
  #       {
  #         'name' => {
  #           'en' => 'Language Selection', 'fr' => 'Sélection de la Langue'
  #         },
  #         'save_on_step_completion' => true,
  #         'sections' => [{
  #           'span' => '1',
  #           'title' => {
  #             'en' => 'Default Language', 'fr' => 'Langue par Défaut'
  #           },
  #           'description' => {
  #             'en' => 'This is the main language of your account.',
  #             'fr' => 'Il s\'agit de la langue principale de votre compte.'
  #           },
  #           'fields' => [{
  #             'name' => 'default_language_code_x',
  #             'type' => 'select',
  #             'span' => '6',
  #             'options' => {
  #               'en' => [%w[English en], %w[French fr], %w[Spanish es]],
  #               'fr' => [%w[Anglais en], %w[Français fr], %w[Espagnol es]]
  #             },
  #             'validations' => {
  #               'presence' => {
  #                 'message' => {
  #                   'en' => "Language selection can't be blank",
  #                   'fr' => 'La sélection de la langue ne peut pas être vide'
  #                 }
  #               }
  #             }
  #           }],
  #           'description' => {
  #             'en' => 'Choose the main language of your account.',
  #             'fr' => 'Choisissez la langue principale de votre site internet'
  #           }
  #         }]
  #       },
  #       {
  #         'name' => {
  #           'en' => 'LMS Type Selection', 'fr' => 'Sélection du Type de LMS'
  #         },
  #         'save_on_step_completion' => true,
  #         'sections' => [{
  #           'span' => '1',
  #           'title' => {
  #             'en' => 'Choose your LMS', 'fr' => 'Choisissez votre LMS'
  #           },
  #           'description' => {
  #             'en' => 'This is the LMS you want to connect Yunoo to.',
  #             'fr' => "Il s'agit du LMS auquel vous souhaitez connecter Yunoo."
  #           },
  #           'fields' => [{
  #             'name' => 'lms_type',
  #             'span' => '6',
  #             'type' => 'select',
  #             'options' => {
  #               'en' => [%w[360Learning three_sixty_learning], ['Rise up', 'rise_up']],
  #               'fr' => [%w[360Learning three_sixty_learning], ['Rise up', 'rise_up']]
  #             },
  #             'validations' => {
  #               'presence' => {
  #                 'message' => {
  #                   'en' => "LMS type selection can't be blank",
  #                   'fr' => 'La sélection du type de LMS ne peut pas être vide'
  #                 }
  #               }
  #             }
  #           }]
  #         }]
  #       },
  #       {
  #         'name' => {
  #           'en' => 'Currency Selection', 'fr' => 'Sélection de la Devise'
  #         },
  #         'save_on_step_completion' => true,
  #         'sections' => [{
  #           'span' => '1',
  #           'title' => {
  #             'en' => 'Default Currency', 'fr' => 'Devise par Défaut'
  #           },
  #           'span' => '1',
  #           'fields' => [{
  #             'name' => 'default_currency_code_x',
  #             'type' => 'select',
  #             'span' => '6',
  #             # 'label' => {
  #             #   'en' => 'Currency', 'fr' => 'Devise'
  #             # },
  #             'options' => {
  #               'en' => [%w[USD usd], %w[EUR eur], %w[GBP gbp]],
  #               'fr' => [%w[USD usd], %w[EUR eur], %w[GBP gbp]]
  #             },
  #             'validations' => {
  #               'presence' => {
  #                 'message' => {
  #                   'en' => "Currency selection can't be blank",
  #                   'fr' => 'La sélection de la devise ne peut pas être vide'
  #                 }
  #               }
  #             }
  #           }],
  #           'description' => {
  #             'en' => 'Select the default currency for transactions.',
  #             'fr' => 'Sélectionnez la devise par défaut pour les transactions.'
  #           }
  #         }],
  #         'description' => {
  #           'en' => 'Choose your default currency.',
  #           'fr' => 'Choisissez votre devise par défaut.'
  #         }
  #       },
  #       {
  #         'name' => {
  #           'en' => 'Not a robot ?', 'fr' => 'Êtes vous un robot'
  #         },
  #         'sections' => [{
  #           'span' => '1',
  #           'title' => {
  #             'en' => 'Not a robot', 'fr' => 'Êtes vous un robot'
  #           },
  #           'span' => '1',
  #           'fields' => [{
  #             'name' => 'recaptcha',
  #             'type' => 'recaptcha',
  #             'validations' => {
  #               'presence' => {
  #                 'message' => {
  #                   'en' => "Please check the box to prove you're not a robot",
  #                   'fr' => 'Veuillez cocher la case pour prouver que vous n\'êtes pas un robot'
  #                 }
  #               }
  #             }
  #           }],
  #           'description' => {
  #             'en' => 'Prove you are not a robot.',
  #             'fr' => 'Prouvez que vous n\'êtes pas un robot.'
  #           }
  #         }],
  #         'description' => {
  #           'en' => 'Prove you are not a robot.',
  #           'fr' => 'Prouvez que vous n\'êtes pas un robot.'
  #         }
  #       }
  #     ]
  #     # {
  #     #   name: { en: 'Rise Up API Keys', fr: 'Clés API Rise Up' },
  #     #   save_on_step_completion: true,
  #     #   conditions: {
  #     #     rules: [
  #     #       {
  #     #         field: 'lms_type',
  #     #         value: 'rise_up'
  #     #       }
  #     #     ]
  #     #   },
  #     #   sections: [
  #     #     {
  #     #       title: { en: 'Rise Up API Configuration', fr: 'Configuration API Rise Up' },
  #     #       fields: [
  #     #         {
  #     #           name: 'rise_up_secret_key',
  #     #           type: 'password',
  #     #           label: { en: 'Rise Up Secret Key', fr: 'Clé Secrète Rise Up' },
  #     #           validations: {
  #     #             presence: {
  #     #               message: {
  #     #                 en: "Rise Up Secret Key can't be blank",
  #     #                 fr: 'La clé secrète Rise Up ne peut pas être vide'
  #     #               }
  #     #             }
  #     #           }
  #     #         },
  #     #         {
  #     #           name: 'rise_up_public_key',
  #     #           type: 'password',
  #     #           label: { en: 'Rise Up Public Key', fr: 'Clé Publique Rise Up' },
  #     #           validations: {
  #     #             presence: {
  #     #               message: {
  #     #                 en: "Rise Up Public Key can't be blank",
  #     #                 fr: 'La clé publique Rise Up ne peut pas être vide'
  #     #               }
  #     #             }
  #     #           }
  #     #         }
  #     #       ],
  #     #       description: { en: 'Enter your Rise Up API keys.', fr: 'Entrez vos clés API Rise Up.' }
  #     #     }
  #     #   ]
  #     # },
  #     # {
  #     #   name: { en: '360Learning API Keys', fr: 'Clés API 360Learning' },
  #     #   save_on_step_completion: true,
  #     #   conditions: {
  #     #     rules: [
  #     #       {
  #     #         field: 'lms_type',
  #     #         value: 'three_sixty_learning'
  #     #       }
  #     #     ]
  #     #   },
  #     #   sections: [
  #     #     {
  #     #       title: { en: '360Learning API Configuration', fr: 'Configuration API 360Learning' },
  #     #       fields: [
  #     #         {
  #     #           name: 'three_sixty_learning_secret',
  #     #           type: 'password',
  #     #           label: { en: '360Learning Secret Key', fr: 'Clé Secrète 360Learning' },
  #     #           validations: {
  #     #             presence: {
  #     #               message: {
  #     #                 en: "360Learning Secret Key can't be blank",
  #     #                 fr: 'La clé secrète 360Learning ne peut pas être vide'
  #     #               }
  #     #             }
  #     #           }
  #     #         },
  #     #         {
  #     #           name: 'three_sixty_learning_public_key',
  #     #           type: 'password',
  #     #           label: { en: '360Learning Public Key', fr: 'Clé Publique 360Learning' },
  #     #           validations: {
  #     #             presence: {
  #     #               message: {
  #     #                 en: "360Learning Public Key can't be blank",
  #     #                 fr: 'La clé publique 360Learning ne peut pas être vide'
  #     #               }
  #     #             }
  #     #           }
  #     #         }
  #     #       ],
  #     #       description: { en: 'Enter your 360Learning API keys.', fr: 'Entrez vos clés API 360Learning.' }
  #     #     }
  #     #   ]
  #     # },
  #     # { name: 'review', title: 'Review Your Information', is_review_step: true }
  #   }
  # end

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
