
# frozen_string_literal: true

# TODO: add logs
namespace :forms do
  desc 'create registration form'
  task update_registration_form: :environment do
    form = MagicForms::Form.find_by_name('yunoo_registration')
    form.update(
      config:   {
        'progress_bar' => true,
        'styles' => {
          'step-indicator-active-color' => '#FF6933',
          'step-indicator-active-border-color' => '#FF6933',
          'progress_bar_fill_color' => '#FF6933',
          'success_color' => '#FF6933',
          'error_color' => '#FF6933',
          'navigation_next_bg_color' => '#FF6933',
          'navigation_next_border_radius' => '0.5rem',
          'navigation_next_color' => '#FFFFFF',
          'navigation_previous_bg_color' => '#FFFFFF',
          'navigation_previous_border_radius' => '0.5rem',
          'navigation_previous_color' => '#FF6933',
          'navigation_next_border_color' => '#FF6933',
          'navigation_previous_border_color' => '#FF6933',
          'navigation_submit_bg_color' => '#FF6933',
          'navigation_submit_border_radius' => '0.5rem',
          'navigation_submit_color' => '#FFFFFF'
        },
        'show_completed_steps' => false,
        'save_to_form_results' => true,
        'steps' => [
          {
            'name' => {
              'en' => 'Ready to start ?', 'fr' => 'Prêt à commencer ?'
            },
            'description' => {
              'en' => "We'll help you get set up based on your business needs.",
              'fr' => 'Nous vous aiderons à vous mettre en place en fonction de vos besoins commerciaux.'
            },
            'save_on_step_completion' => true,
            'sections' => [{
              'span' => '1',
              'title' => {
                'en' => "Let's get started. We'll set up your account in a few steps. Ready ?", 'fr' => 'Nous allons vous aider à mettre en place votre site en quelques étapes. Prêt à commencer ?'
              },
            }]
          },
          {
            'name' => {
              'en' => 'Account Email', 'fr' => 'Email du Compte'
            },
            'save_on_step_completion' => true,
            'sections' => [{
              'span' => '1',
              'title' => {
                'en' => 'Email Address', 'fr' => 'Veuillez renseigner votre adresse Email'
              },
              'description' => {
                'en' => 'Provide your email address.', 'fr' => "Il s'agit de l'addresse email qui sera associé à votre compte."
              },
              'fields' => [{
                'span' => '6',
                'name' => 'email',
                'type' => 'email',
                'validations' => {
                  'async' => {
                    endpoint: 'accounts/validate_email',
                    message: {
                      'en' => 'Email is already taken',
                      'fr' => "L'email est déjà pris"
                    }
                  },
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
                }
              }]
            }],
            'description' => {
              'en' => 'Enter the email for your account.',
              'fr' => "Entrez l'email pour votre compte."
            }
          },
          {
            'name' => {
              'en' => 'Subdomain Configuration', 'fr' => 'Configuration du Sous-domaine'
            },
            'save_on_step_completion' => true,
            'sections' => [{
              'span' => '1',
              'title' => {
                'en' => 'Choose your Subdomain', 'fr' => 'Choisissez votre sous-domaine'
              },
              'fields' => [{
                'span' => '6',
                'name' => 'subdomain',
                'type' => 'text',
                'validations' => {
                  'format' => {
                    'pattern' => '^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$',
                    'message' => {
                      'en' => 'Enter a valid subdomain', 'fr' => 'Entrez un sous-domaine valide'
                    }
                  },
                  'async' => {
                    endpoint: 'accounts/validate_subdomain',
                    message: {
                      'en' => 'Subdomain is already taken',
                      'fr' => 'Le sous-domaine est déjà pris'
                    }
                  },
                  'presence' => {
                    'message' => {
                      'en' => "Subdomain can't be blank",
                      'fr' => 'Le sous-domaine ne peut pas être vide'
                    }
                  }
                }
              }],
              'description' => {
                'en' => 'This is the subdomain on which your site will be deployed. For example: myshop.yunoo.io. You will be able to deploy your site on your own domain name later.',
                'fr' => "Il s'agit du sous-domaine sur lequel votre site sera déployé. Par ex: maboutique. Vous pourrez par la suite déployer votre site sur votre propre nom de domaine."
              }
            }],
            'description' => {
              'en' => 'Set up your subdomain.', 'fr' => 'Configurez votre sous-domaine.'
            }
          },
          {
            'name' => {
              'en' => 'Language Selection', 'fr' => 'Sélection de la Langue'
            },
            'save_on_step_completion' => true,
            'sections' => [{
              'span' => '1',
              'title' => {
                'en' => 'Default Language', 'fr' => 'Langue par Défaut'
              },
              'description' => {
                'en' => 'This is the main language of your account.',
                'fr' => 'Il s\'agit de la langue principale de votre compte.'
              },
              'fields' => [{
                'name' => 'default_language_code_x',
                'type' => 'select',
                'span' => '6',
                'options' => {
                  'en' => [%w[French fr], %w[English en], %w[Spanish es]],
                  'fr' => [%w[Français fr], %w[Anglais en], %w[Espagnol es]]
                },
                'validations' => {
                  'presence' => {
                    'message' => {
                      'en' => "Language selection can't be blank",
                      'fr' => 'La sélection de la langue ne peut pas être vide'
                    }
                  }
                }
              }],
              'description' => {
                'en' => 'Choose the main language of your account.',
                'fr' => 'Choisissez la langue principale de votre site internet'
              }
            }]
          },
          {
            'name' => {
              'en' => 'Currency Selection', 'fr' => 'Sélection de la Devise'
            },
            'save_on_step_completion' => true,
            'sections' => [{
              'span' => '1',
              'title' => {
                'en' => 'Default Currency', 'fr' => 'Devise par Défaut'
              },
              'span' => '1',
              'fields' => [{
                'name' => 'default_currency_code_x',
                'type' => 'select',
                'span' => '6',
                'options' => {
                  'en' => [%w[EUR eur], %w[USD usd], %w[GBP gbp]],
                  'fr' => [%w[EUR eur], %w[USD usd], %w[GBP gbp]]
                },
                'validations' => {
                  'presence' => {
                    'message' => {
                      'en' => "Currency selection can't be blank",
                      'fr' => 'La sélection de la devise ne peut pas être vide'
                    }
                  }
                }
              }],
              'description' => {
                'en' => 'Select the default currency for transactions.',
                'fr' => 'Sélectionnez la devise par défaut pour les transactions.'
              }
            }],
            'description' => {
              'en' => 'Choose your default currency.',
              'fr' => 'Choisissez votre devise par défaut.'
            }
          },
          {
            'name' => {
              'en' => 'LMS Type Selection', 'fr' => 'Sélection du Type de LMS'
            },
            'save_on_step_completion' => true,
            'sections' => [{
              'span' => '1',
              'title' => {
                'en' => 'Choose your LMS', 'fr' => 'Choisissez votre LMS'
              },
              'description' => {
                'en' => 'This is the LMS you want to connect Yunoo to.',
                'fr' => "Il s'agit du LMS auquel vous souhaitez connecter Yunoo."
              },
              'fields' => [{
                'name' => 'lms_type',
                'span' => '6',
                'type' => 'select',
                'options' => {
                  'en' => [['No LMS', 'no_lms'], %w[360Learning three_sixty_learning], ['Rise up', 'rise_up'], ['Moodle', 'moodle']],
                  'fr' => [['Pas de LMS', 'no_lms'], %w[360Learning three_sixty_learning], ['Rise up', 'rise_up'], ['Moodle', 'moodle']]
                },
                'validations' => {
                  'presence' => {
                    'message' => {
                      'en' => "LMS type selection can't be blank",
                      'fr' => 'La sélection du type de LMS ne peut pas être vide'
                    }
                  }
                }
              }]
            }]
          }
        ]
      }
    )
  end

  task create_registration_form: :environment do
    MagicForms::Form.create(
      account: Account.find_by_name("main_app"),
      name: "yunoo_registration",
      config: {
        'with_progress_bar' => true,
        'show_completed_steps' => false,
        'save_to_form_results' => true,
        'steps' => [
          {
            'name' => {
              'en' => 'Account Email',
              'fr' => 'Email du Compte'
            },
            'save_on_step_completion' => true,
            'sections' => [
              {
                'title' => {
                  'en' => 'Email Address',
                  'fr' => 'Adresse Email'
                },
                'fields' => [
                  {
                    'span' => '6',
                    'name' => 'email',
                    'type' => 'email',
                    'validations' => {
                      'async' => {
                        'endpoint' => 'accounts/validate_email',
                        'message' => {
                          'en' => 'Email is already taken',
                          'fr' => "L'email est déjà pris"
                        }
                      },
                      'email' => {
                        'message' => {
                          'en' => 'Enter a valid email',
                          'fr' => 'Entrez un email valide'
                        }
                      },
                      'presence' => {
                        'message' => {
                          'en' => "Email can't be blank",
                          'fr' => "L'email ne peut pas être vide"
                        }
                      }
                    }
                  }
                ],
                'description' => {
                  'en' => 'Provide your email address.',
                  'fr' => 'Fournissez votre adresse email.'
                }
              }
            ],
            'description' => {
              'en' => 'Enter the email for your account.',
              'fr' => "Entrez l'email pour votre compte."
            }
          },
          {
            'name' => {
              'en' => 'Subdomain Configuration',
              'fr' => 'Configuration du Sous-domaine'
            },
            'save_on_step_completion' => true,
            'sections' => [
              {
                'title' => {
                  'en' => 'Subdomain',
                  'fr' => 'Sous-domaine'
                },
                'fields' => [
                  {
                    'span' => '6',
                    'name' => 'subdomain',
                    'type' => 'text',
                    'validations' => {
                      'format' => {
                        'pattern' => '^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$',
                        'message' => {
                          'en' => 'Enter a valid subdomain',
                          'fr' => 'Entrez un sous-domaine valide'
                        }
                      },
                      'async' => {
                        'endpoint' => 'accounts/validate_subdomain',
                        'message' => {
                          'en' => 'Subdomain is already taken',
                          'fr' => 'Le sous-domaine est déjà pris'
                        }
                      },
                      'presence' => {
                        'message' => {
                          'en' => "Subdomain can't be blank",
                          'fr' => 'Le sous-domaine ne peut pas être vide'
                        }
                      }
                    }
                  }
                ],
                'description' => {
                  'en' => 'Choose a subdomain for your account.',
                  'fr' => 'Choisissez un sous-domaine pour votre compte.'
                }
              }
            ],
            'description' => {
              'en' => 'Set up your subdomain.',
              'fr' => 'Configurez votre sous-domaine.'
            }
          },
          {
            'name' => {
              'en' => 'Language Selection',
              'fr' => 'Sélection de la Langue'
            },
            'save_on_step_completion' => true,
            'sections' => [
              {
                'title' => {
                  'en' => 'Default Language',
                  'fr' => 'Langue par Défaut'
                },
                'fields' => [
                  {
                    'name' => 'default_language_code_x',
                    'type' => 'select',
                    'span' => '6',
                    'options' => {
                      'en' => [%w[English en], %w[French fr], %w[Spanish es]],
                      'fr' => [%w[Anglais en], %w[Français fr], %w[Espagnol es]]
                    },
                    'validations' => {
                      'presence' => {
                        'message' => {
                          'en' => "Language selection can't be blank",
                          'fr' => 'La sélection de la langue ne peut pas être vide'
                        }
                      }
                    }
                  }
                ],
                'description' => {
                  'en' => 'Choose the main language of your account.',
                  'fr' => 'Choisissez la langue principale de votre compte.'
                }
              }
            ],
            'description' => {
              'en' => 'Select the main language for your account.',
              'fr' => 'Sélectionnez la langue principale pour votre compte.'
            }
          },
          {
            'name' => {
              'en' => 'LMS Type Selection',
              'fr' => 'Sélection du Type de LMS'
            },
            'save_on_step_completion' => true,
            'sections' => [
              {
                'title' => {
                  'en' => 'LMS Options',
                  'fr' => 'Options de LMS'
                },
                'fields' => [
                  {
                    'name' => 'lms_type',
                    'span' => '6',
                    'type' => 'select',
                    'options' => {
                      'en' => [%w[360Learning three_sixty_learning], ['Rise Up', 'rise_up']],
                      'fr' => [%w[360Learning three_sixty_learning], ['Rise Up', 'rise_up']]
                    },
                    'validations' => {
                      'presence' => {
                        'message' => {
                          'en' => "LMS type selection can't be blank",
                          'fr' => 'La sélection du type de LMS ne peut pas être vide'
                        }
                      }
                    }
                  }
                ],
                'description' => {
                  'en' => 'Select your preferred LMS.',
                  'fr' => 'Sélectionnez votre LMS préféré.'
                }
              }
            ],
            'description' => {
              'en' => 'Choose the type of Learning Management System.',
              'fr' => "Choisissez le type de système de gestion de l'apprentissage."
            }
          },
          {
            'name' => {
              'en' => 'Enterprise Features',
              'fr' => "Fonctionnalités d'Entreprise"
            },
            'save_on_step_completion' => true,
            'sections' => [
              {
                'title' => {
                  'en' => 'Enterprise Features Activation',
                  'fr' => "Activation des Fonctionnalités d'Entreprise"
                },
                'fields' => [
                  {
                    'name' => 'enterprise_features',
                    'type' => 'checkbox',
                    'span' => '6'
                  }
                ],
                'description' => {
                  'en' => 'Choose whether to activate enterprise features.',
                  'fr' => "Choisissez d'activer ou non les fonctionnalités d'entreprise."
                }
              }
            ],
            'description' => {
              'en' => 'Decide on enterprise features activation.',
              'fr' => "Décidez de l'activation des fonctionnalités d'entreprise."
            }
          },
          {
            'name' => {
              'en' => 'Currency Selection',
              'fr' => 'Sélection de la Devise'
            },
            'save_on_step_completion' => true,
            'sections' => [
              {
                'title' => {
                  'en' => 'Default Currency',
                  'fr' => 'Devise par Défaut'
                },
                'fields' => [
                  {
                    'name' => 'default_currency_code_x',
                    'type' => 'select',
                    'span' => '6',
                    'options' => {
                      'en' => [%w[USD usd], %w[EUR eur], %w[GBP gbp]],
                      'fr' => [%w[USD usd], %w[EUR eur], %w[GBP gbp]]
                    },
                    'validations' => {
                      'presence' => {
                        'message' => {
                          'en' => "Currency selection can't be blank",
                          'fr' => 'La sélection de la devise ne peut pas être vide'
                        }
                      }
                    }
                  }
                ],
                'description' => {
                  'en' => 'Select the default currency for transactions.',
                  'fr' => 'Sélectionnez la devise par défaut pour les transactions.'
                }
              }
            ],
            'description' => {
              'en' => 'Choose your default currency.',
              'fr' => 'Choisissez votre devise par défaut.'
            }
          }
        ]
      }      
    )
  end

  task update_registration_request_form: :environment do
    a.update(registration_request_data_config:
      {
        'styles' => {
          'step-indicator-active-color' => '#FF6933',
          'step-indicator-active-border-color' => '#FF6933',
          'progress_bar_fill_color' => '#FF6933',
          'success_color' => '#FF6933',
          'error_color' => '#FF6933',
          'navigation_next_bg_color' => '#FF6933',
          'navigation_next_border_radius' => '0.5rem',
          'navigation_next_color' => '#F44B02',
          'navigation_previous_bg_color' => '#F44B02',
          'navigation_previous_border_radius' => '0.5rem',
          'navigation_previous_color' => '#FF6933',
          'navigation_next_border_color' => '#FF6933',
          'navigation_previous_border_color' => '#FF6933',
          'navigation_submit_bg_color' => '#F44B02',
          'navigation_submit_border_radius' => '0.5rem',
          'navigation_submit_color' => '#FFFFFF'
        },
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
    )
  end
    
      # 'styles' => {
      #   'step-indicator-active-color' => '#FF6933',
      #   'step-indicator-active-border-color' => '#FF6933',
      #   'progress_bar_fill_color' => '#FF6933',
      #   'success_color' => '#FF6933',
      #   'error_color' => '#FF6933',
      #   'navigation_next_bg_color' => '#FF6933',
      #   'navigation_next_border_radius' => '0.5rem',
      #   'navigation_next_color' => '#F44B02',
      #   'navigation_previous_bg_color' => '#F44B02',
      #   'navigation_previous_border_radius' => '0.5rem',
      #   'navigation_previous_color' => '#FF6933',
      #   'navigation_next_border_color' => '#FF6933',
      #   'navigation_previous_border_color' => '#FF6933',
      #   'navigation_submit_bg_color' => '#F44B02',
      #   'navigation_submit_border_radius' => '0.5rem',
      #   'navigation_submit_color' => '#FFFFFF'
      # },
   
end

# {
#   'styles' => {
#     'step-indicator-active-color' => '#FF6933',
#     'step-indicator-active-border-color' => '#FF6933',
#     'progress_bar_fill_color' => '#FF6933',
#     'success_color' => '#FF6933',
#     'error_color' => '#FF6933',
#     'navigation_next_bg_color' => '#013B72',
#     'navigation_next_border_radius' => '0.5rem',
#     'navigation_next_color' => '#F44B02',
#     'navigation_previous_bg_color' => '#F44B02',
#     'navigation_previous_border_radius' => '0.5rem',
#     'navigation_previous_color' => '#FF6933',
#     'navigation_next_border_color' => '#FF6933',
#     'navigation_previous_border_color' => '#FF6933',
#     'navigation_submit_bg_color' => '#013B72',
#     'navigation_submit_border_radius' => '0.5rem',
#     'navigation_submit_color' => '#013B72'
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
#               'validations' => { 'presence' => { 'message' => "Company name can't be blank" } } }
#           ]
#         },
#         {
#           'title' => { 'en' => 'Address', 'fr' => 'Adresse' },
#           'description' => { 'en' => 'Enter your address details.', 'fr' => 'Entrez les détails de votre adresse.' },
#           'fields' => [
#             { 'name' => 'data[city]', 'type' => 'text', 'label' => { 'en' => 'City', 'fr' => 'Ville' }, 
#               'validations' => { 'presence' => { 'message' => "City can't be blank" } } },
#             { 'name' => 'data[country]', 'type' => 'text', 'label' => { 'en' => 'Country', 'fr' => 'Pays' }, 
#               'validations' => { 'presence' => { 'message' => "Country can't be blank" } } },
#             { 'name' => 'data[line_1]', 'type' => 'text', 'label' => { 'en' => 'Address Line 1', 'fr' => 'Adresse Ligne 1' }, 
#               'validations' => { 'presence' => { 'message' => "Address Line 1 can't be blank" } } },
#             { 'name' => 'data[line_2]', 'type' => 'text', 'label' => { 'en' => 'Address Line 2', 'fr' => 'Adresse Ligne 2' } },
#             { 'name' => 'data[zip_code]', 'type' => 'text', 'label' => { 'en' => 'Zip Code', 'fr' => 'Code Postal' }, 
#               'validations' => { 'format' => { 'pattern' => "\\d+", 'message' => "Enter a valid zip code" } } }
#           ]
#         },
#         {
#           'title' => { 'en' => 'Administrative Contact Information', 'fr' => 'Informations du contact Administratif' },
#           'description' => { 'en' => 'Enter the information of the person who will validate the registration', 'fr' => "Entrez les informations du administratif qui validera l'inscription" },
#           'fields' => [
#             { 'name' => 'data[first_name]', 'type' => 'text', 'label' => { 'en' => 'First Name', 'fr' => 'Prénom' }, 
#               'validations' => { 'presence' => { 'message' => "First name can't be blank" } } },
#             { 'name' => 'data[last_name]', 'type' => 'text', 'label' => { 'en' => 'Last Name', 'fr' => 'Nom de Famille' }, 
#               'validations' => { 'presence' => { 'message' => "Last name can't be blank" } } },
#             { 'name' => 'data[phone_number]', 'type' => 'tel', 'label' => { 'en' => 'Phone Number', 'fr' => 'Numéro de Téléphone' }, 
#               'validations' => { 'format' => { 'pattern' => "\\d+", 'message' => "Enter a valid phone number" } } },
#             { 'name' => 'data[email]', 'type' => 'email', 'label' => { 'en' => 'Email', 'fr' => 'E-mail' }, 
#               'validations' => { 'email' => { 'message' => "Enter a valid email" }, 'presence' => { 'message' => "Email can't be blank" } } }
#           ]
#         },
#         {
#           'title' => { 'en' => 'General Informations', 'fr' => 'Information Générales' },
#           'description' => { 'en' => 'Enter your bundle ref and the learner details', 'fr' => "Renseignez votre numéro de bundle et les informations liées à l'apprenant" },
#           'fields' => [
#             { 'name' => 'data[bundle_ref]', 'type' => 'text', 'label' => { 'en' => 'Bundle Ref', 'fr' => 'Numéro de Bundle' },
#               'validations' => { 'presence' => { 'message' => "Bundle ref can't be blank" } } },
#             { 'name' => 'data[learner_first_name]', 'type' => 'text', 'label' => { 'en' => 'Learner First Name', 'fr' => 'Prénom de l\'Apprenant' },
#               'validations' => { 'presence' => { 'message' => "Learner first name can't be blank" } } },
#             { 'name' => 'data[learner_last_name]', 'type' => 'text', 'label' => { 'en' => 'Learner Last Name', 'fr' => 'Nom de Famille de l\'Apprenant' },
#               'validations' => { 'presence' => { 'message' => "Learner last name can't be blank" } } },
#             { 'name' => 'data[learner_email]', 'type' => 'email', 'label' => { 'en' => 'Learner Email', 'fr' => 'E-mail de l\'Apprenant' },
#               'validations' => { 'email' => { 'message' => "Enter a valid email" }, 'presence' => { 'message' => "Learner email can't be blank" } } },
#             { 'name' => 'data[learner_country]', 'type' => 'text', 'label' => { 'en' => 'Learner Country', 'fr' => 'Pays de l\'Apprenant' } },
#             { 
#               'name' => 'data[learner_time_zone]', 
#               'type' => 'select', 
#               'options' => {
#                 'en' => [["Central Standard Time, USA", "London, United Kingdom", "Paris - France"], ["Central Standard Time, USA", "London, United Kingdom", "Paris - France"]],
#                 'fr' => [["Central Standard Time, USA", "Londres, Royaume Uni", "Paris - France"], ["Central Standard Time, USA", "London, United Kingdom", "Paris - France"]]
#               },
#               'label' => { 'en' => 'Choose your time zone', 'fr' => 'Choix de la Time Zone' },
#               'validations' => { 'presence' => { 'message' => "Learner time zone can't be blank" } } 
#             }
#           ]
#         },
#         {
#           'title' => { 'en' => 'Message', 'fr' => 'Message' },
#           'description' => { 'en' => 'Enter your message', 'fr' => 'Entrez votre message' },
#           'fields' => [
#             { 'name' => 'data[message]', 'type' => 'textarea', 'label' => { 'en' => 'Message', 'fr' => 'Message' } }
#           ]
#         },
#         {
#           'title' => { 'en' => 'Choose Items', 'fr' => 'Choisissez des Articles' },
#           'description' => { 'en' => 'Select the items you wish to include.', 'fr' => 'Sélectionnez les articles que vous souhaitez inclure.' },
#           'partial' => 'line_items_form'
#         }
#       ]
#     }
#   ]
# }
