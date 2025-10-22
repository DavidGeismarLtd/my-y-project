namespace :accounts do
  desc 'create api'
  task :create_api => [:environment] do
    Account.create!(name: 'api', subdomain: 'api', domain: ENV.fetch('APP_DOMAIN'), email: "davidgeismar@yunoo.io", lms_type: "rise_up")
  end

  desc 'create riseup test data'
  task :create_riseup_test_data, %i[style_type email] => [:environment] do |_task, args|
    style_type = args[:style_type] || nil
    email = args[:email] || nil
    puts RiseUp::CreateAccountTestPayloadService.call(style_type:, email:)
  end


  desc 'migrate riseup trainings'
  task migrate_riseup_trainings: :environment do
    Account.where(lms_type: 'rise_up').find_each do |account|
      account.lms_client.retrieve_all_pages_trainings.each do |training|
        RiseUp::Training.upsert_from_rise_up(training, account)
      end
    end
  end


  desc 'migrate riseup modules'
  task migrate_immerscio_riseup_modules: :environment do
    immerscio = Account.find_by_name('immerscio')
    immerscio.lms_client.retrieve_all_pages_modules.each do |lms_module|
      RiseUp::Module.upsert_from_rise_up(lms_module, immerscio)
    end
  end

  desc 'migrate riseup modules'
  task migrate_riseup_modules: :environment do
    Account.where(lms_type: 'rise_up').find_each do |account|
      account.lms_client.retrieve_all_pages_modules.each do |lms_module|
        RiseUp::Module.upsert_from_rise_up(lms_module, account)
      end
    end
  end


  desc 'Destroys previous account owner and creates a new one'
  task :switch_account_owner, %i[account_name account_owner_email] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    account_owner_email = args[:account_owner_email]
    account.account_owner.destroy
    # invites a new account_owner
    account_owner = AccountOwner.new(
      email: account_owner_email,
      account:
    )
    account_owner.save(validate: false)

    account.update!(account_owner_id: account_owner.id)
    account.account_owner.invite!
  end

  task generate_slugs: [:environment] do
    RiseUp::Training.find_each do |training|
      training.save
    end

    RiseUp::TrainingPath.find_each do |training_path|
      training_path.save
    end

    RiseUp::Group.find_each do |group|
      group.save
    end

    RiseUp::Session.find_each do |session|
      session.save
    end

    RiseUp::SessionGroup.find_each do |session_group|
      session_group.save
    end

    ThreeSixtyLearning::Program.find_each do |program|
      program.save
    end

    ThreeSixtyLearning::Path.find_each do |path|
      path.save
    end

    ThreeSixtyLearning::PathSession.find_each do |path_session|
      path_session.save
    end

    ThreeSixtyLearning::Session.find_each do |session|
      session.save
    end
  end

  desc 'make languages iso with riseup'
  task create_riseup_languages: [:environment] do
    Language::RISE_UP_LOCALE_CODES.each do |locale|
      Language.create!(code: locale, name: locale, slug: locale.parameterize)
    end
  end

  desc 'Add Languags'
  task :add_languages, %i[languages account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    language_codes = args[:languages].split ' '
    languages = Language.where(code: language_codes)
    languages.each do |language|
      AccountsLanguage.create(
        language:,
        account:
      )

      if account.maglev_site
        Maglev::Pro::AddSiteLocale.call(
          site: account.maglev_site,
          locale: Maglev::Site::Locale.new(label: language.name.capitalize, prefix: language.code)
        )
      end
    end
  end

  task update_stripe_customer_portal: [:environment] do
    include StripeSupport
    Account.find_each do |account|
      individual_customer_portal_config = Stripe::BillingPortal::Configuration.create(
        INDIVIDUAL_STRIPE_CUSTOMER_PORTAL_CONFIGURATION,
        stripe_headers(account:)
      )
      account.update(
        individual_stripe_customer_portal_configuration_id: individual_customer_portal_config.id
      )
    end
  end

  desc 'resets all accounts last_lms_sync_date'
  task reset_last_lms_sync_date: :environment do
    Account.update_all(last_lms_sync_date: nil)
  end

  desc 'add auto_sync to prod accounts'
  task auto_sync_accounts: :environment do
    %w[Demo Ecocert koida prestashop thetribe].each do |account_name|
      Account.find_by_name(account_name).update(auto_sync: true)
    end
  end

  desc 'sync all accounts'
  task sync_accounts: :environment do
    Account.auto_sync.where.not(domain: nil, subdomain: nil).each(&:synchronise_remote_resources!)
  end

  task :sync_account_with_lms, %i[account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    account.synchronise_remote_resources!
  end

  task destroy_demo_accounts: :environment do
    # destroy all demo accounts that were created more than 1 day ago
    Account.where(demo_status: true).where('created_at < ?', 1.day.ago).destroy_all
    # destroy all accounts where name starts_with renault
  end

  task create_main_account: :environment do
    AccountCreationService.call(
      subdomain: 'app',
      account_owner_email: 'david@superadmin.com',
      default_language: 'fr',
      account_currency: 'EUR',
      lms_type: nil,
      enterprise_features: 'true',
      with_stripe_account: false
    )
  end

  # bundle exec rake accounts:create_demo_account
  # bundle exec rake accounts:create_demo_account\["paribasuniq1e23939","davidgeismar+demo-moodle-2@yunoo.io","true","fr","EUR","rise_up","true","true","group.bnpparibas","true","formations dans le domaine bancaire","finance"\]
  # bundle exec rake accounts:create_demo_account\["reknow-academy","davidgeismar+demo-dormakaba-2@yunoo.io","true","fr","en","EUR","USD","rise_up","true","true","nil","https://api.typeform.com/responses/files/5ad233f12b3af9f8a28d52b7a5299cadece6d1029900671ee614fc5c876ffd85/ReKnow_university.png","true","Automobile moderne, connecté, recyclable, électrique","automobile"\]
  # bundle exec rake accounts:create_demo_account\["paribas3d73889","davidgeismar+demo-moodle-2@yunoo.io","true","fr","en","EUR","USD","rise_up","true","true","group.bnpparibas","nil","true","formations dans le domaine bancaire","finance"\]
  # bundle exec rake accounts:create_demo_account\["dormakaba3d73889","davidgeismar+demo-moodle-2@yunoo.io","true","fr","en","EUR","USD","rise_up","true","true","dormakaba.com","nil","true","nil","nil"\]
  # bundle exec rake accounts:create_demo_account\["sinequa","davidgeismar+sinequak@yunoo.io","true","fr","en","EUR","USD","rise_up","true","true","sinequa.com","nil","true","nil","nil"\]
  # bundle exec rake accounts:create_demo_account\["wimi","davidgeismar+sinequak@yunoo.io","true","fr","en","EUR","USD","rise_up","true","true","wimi-teamwork.com/","nil","true","nil","nil"\]
  # bundle exec rake accounts:create_demo_account\["sidecare","davidgeismar+sidecare@yunoo.io","true","fr","en","EUR","USD","rise_up","true","true","sidecare.com","nil","true","nil","nil"\]
  # bundle exec rake accounts:create_demo_account\["maikersinstitute","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","nil","https://maikersinstitute.com/wp-content/uploads/2023/09/Design-sans-titre-2-e1695256881243.png","true","Des formations pratiques collaboratives et sur-mesure sur l'IA générative","Education"\]
  # bundle exec rake accounts:create_demo_account\["aptilink","davidgeismar@yunoo.io","false","fr","","EUR","","moodle","true","true","aptilink.com","nil","true","nil","nil"\]
  # heroku run bundle exec rake accounts:create_demo_account\["epc-groupe","davidgeismar@yunoo.io","false","fr","en","EUR","USD","three_sixty_learning","true","true","epc-groupe.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["gyneoncology","davidgeismar@yunoo.io","false","en","","USD","","three_sixty_learning","true","true","gyneoncology.ca","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["wimi-teamwork","davidgeismar@yunoo.io","false","en","","USD","","three_sixty_learning","true","true","wimi-teamwork.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["topsolid","davidgeismar@yunoo.io","false","fr","en","EUR","USD","moodle","true","true","topsolid.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["cerbavet","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","cerbavet.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["ifip","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","ifip.asso.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["e5t","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","e5t.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["zedental","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","zedental.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["momentum-academy","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","momentumacademie.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["mathez-formation","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","mathez-formation.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["aftral","davidgeismar@yunoo.io","false","fr","","EUR","","moodle","true","true","aftral.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["carbone4","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","carbone4.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["hec","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","hec.edu","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["english4french","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","english4french.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["ofrion","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","ofrion.lu","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["insp","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","insp.gouv","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["ofrion","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","nil","https://images.riseup.ai/TYUIHTWsZEuBE1VFT0qOK20Buqc=/0x0:0x0/fit-in/0x0/filters:fill(transparent)/2973%2Fcompany%2Flogos%2FTywGs1oZSsuuyH2rPzzg_ofrion.jpg","true","Ofrion est un organisme de formation spécialisé dans le secteur financier pour répondre aux besoins des organismes bancaires et des entreprises d'assurances. Formation pour l'obtention de l'agrément d agent d assurances et de sous-courtiers. Le parcours de formation continue est élaboré en conformité avec les exigences de la dernière Directive sur la Distribution des Assurances (IDD). Formation en e-Learning, blended learning et présentiel","Formations continue dans le secteur des Banques et Assurances au Luxembourg"\] --app yunoo-b2c-prod
  # bundle exec rake accounts:create_demo_account\["michelin","davidgeismar@yunoo.io","true","fr","","EUR","","three_sixty_learning","true","true","michelin.com","nil","true","nil","nil"\]
  # heroku run bundle exec rake accounts:create_demo_account\["efficience-dentaire","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","efficience-dentaire.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["vetoquinol","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","vetoquinol.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["idaos","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","idaos.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["mbda-solutions","davidgeismar@yunoo.io","false","fr","","EUR","","moodle","true","true","learnylib.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["dthinking-academy","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","dthinking.academy","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["asstsas","davidgeismar@yunoo.io","false","fr","","EUR","","moodle","true","true","asstsas.qc.ca","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["walden","davidgeismar@yunoo.io","false","en","","USD","","three_sixty_learning","true","true","waldenu.edu","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["moocit","davidgeismar@yunoo.io","false","fr","","EUR","","three_sixty_learning","true","true","moocit.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["geodis","davidgeismar@yunoo.io","false","en","","EUR","","rise_up","true","true","geodis.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["murex","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","murex.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["organisme-formavision","davidgeismar@yunoo.io","false","en","","EUR","","moodle","true","true","organisme-formavision.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["smartch","davidgeismar@yunoo.io","false","en","","EUR","","three_sixty_learning","true","true","smartch.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["getbridge","davidgeismar@yunoo.io","false","en","fr","GBP","EUR","rise_up","true","true","getbridge.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["ifpass-2","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","true","ifpass.fr","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["mbda-solutions","davidgeismar@yunoo.io","false","en","fr","EUR","USD","rise_up","true","true","mbda-systems.com","nil","true","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["mbda-solutions","fdavidgeismar@yunoo.io","false","en","fr","EUR","USD","rise_up","true","nil","true","nil","nil","nil","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["marie","marie.verchere@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","0d988fcf8f2f7e27bda9597b8cc09a43","c3906e6caf918a68c733fc3cd06765e3","https://marie-2.riseup.ai/","aQPJNYHGSJ6kvPMwifs0VoCc8kcAkonzQzeBhpZKdQvC07uZChpq8UtG1CXaxoji"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["elodie","elodie.renault@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","58ee2aa726c7d1497ff3eb70f533c54e","bad56509fb943871d1020d19b5eaee02","https://elodie-renault.riseup.ai/","vu7AnJar3DNP6hYfPlSFLoaJ2ek76gZhW74mQzNAedUGmnCaUCUPdY6nYEywu5St"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["olivier","olivier@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","f09587d9076ae81c8c805de13efb59ab","0494a45fe0d15926f1a0645bc155b406","https://olivier.riseup.ai/","2ZdXT3z4v5vORD1qvcgqvbkbHJsY9WY1ooqlg9aPm4aJbzbjEUvw9U8k2imFYxC9"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["pierre","pierre.guesde@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","e4e577e2524cd61b8ae272de4f64ad6c","191ba132763693ee8e314f7b8ade4c0d","https://pierre-guesde.riseup.ai/","1edda729fb4fe234a30d04ee88b03c7bed87fbb76d5336c876b0f8fdf78441d9"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["salome","salome.pellerin@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","4a70751fba7b9f52f04a8858bfd39f1f","cdb4ccda6a5f6f86ae33981d24b632cc","https://salome-pellerin.riseup.ai/","4hPjN1Fce2DChsnNqoUiGM8BDnjUrZoy3ZWwFhcG6zRd0pAArU67CkaH9rhqGYkc"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["gwendoline","gwendoline@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","130150bb3a19c1f231c39753eba43db3","a8b36bc9136a6d5b9d5f9599901698e4","https://gwendoline.riseup.ai/","scCldixjeIdg3waUQSELvkRLrJXLMyUxpVOprqBCAXfMyTZF0qG3w1mP76as9CuQ"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["myriam","myriam.mpassy@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","aee1c3eb15d61aa66cebc46f3d16a744","aee071ef3de0940abc91911d9335aa64","https://myriam-mpassy.riseup.ai/","8c06ad4aaf4ba98ed379b8ad81620f07a87bb6dea0a6afef01c5375d9c3e2791"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["dorine","dorine.ragoub@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","acff674fb4ffdfed38cb0660206858ab","5a048fc0a67ffd33a3ea87908fca05f4","https://dorine.riseup.ai/","kQV7jibWjlfGUCxhj02hC5Ce5JssftrfnJ0Sv5wgdozK2FXHT4spwTfRRGKiHdcc"\] --app yunoo-b2c-prod
  # NEW SESSION
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["anthony","anthony@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","4b69560185a3830dc438758e0e691713","5793baee5aca78835062695070f64aa8","https://anthony.riseup.ai/","kQV7jibWjlfGUCxhj02hC5Ce5JssftrfnJ0Sv5wgdozK2FXHT4spwTfRRGKiHdcc"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["othmane","othmane.belamine@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","7017b197f4b97457a7345ecda603a32f","f9608b619e6b7ddc84b24bbb1d7f66f5","https://othmane-belamine.riseup.ai/","kQV7jibWjlfGUCxhj02hC5Ce5JssftrfnJ0Sv5wgdozK2FXHT4spwTfRRGKiHdcc"\] --app yunoo-b2c-prod
  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["virginie","virginie.theiss@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","7017b197f4b97457a7345ecda603a32f","f9608b619e6b7ddc84b24bbb1d7f66f5","https://virginie-theiss.riseup.ai/","kQV7jibWjlfGUCxhj02hC5Ce5JssftrfnJ0Sv5wgdozK2FXHT4spwTfRRGKiHdcc"\] --app yunoo-b2c-prod

  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["david-2","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod

  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["post","davidgeismar@yunoo.io","false","fr","en","EUR","","rise_up","true","stripe","true","post.lu","nil","true","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod


  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["mbda-system","davidgeismar@yunoo.io","false","en","fr","EUR","USD","rise_up","true","nil","true","mbda-systems.com","nil","true","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod
   # bundle exec heroku run bundle exec rake accounts:create_demo_account\["post","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","nil","true","post.lu","nil","true","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod
  #  bundle exec heroku run bundle exec rake accounts:create_demo_account\["bpi-universite","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","nil","true","universite.bpifrance.fr","nil","true","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod
  #  bundle exec heroku run bundle exec rake accounts:create_demo_account\["groupe-legendre","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","nil","true","groupe-legendre.com/","nil","true","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod


  # bundle exec heroku run bundle exec rake accounts:create_demo_account\["virginie","virginie.theiss@riseup.ai","false","fr","","EUR","","rise_up","true","nil","true","nil","nil","nil","nil","nil","7017b197f4b97457a7345ecda603a32f","f9608b619e6b7ddc84b24bbb1d7f66f5","https://virginie-theiss.riseup.ai/","kQV7jibWjlfGUCxhj02hC5Ce5JssftrfnJ0Sv5wgdozK2FXHT4spwTfRRGKiHdcc"\] --app yunoo-b2c-prod




  #  heroku run bundle exec rake accounts:create_demo_account\["atlantic","davidgeismar@yunoo.io","false","fr","","EUR","","rise_up","true","nil","true","groupe-atlantic.fr","nil","true","nil","nil","19b244bb14019db9b6f972bfe9cf87f9","9b8781a1ef4d4f6d04030d5ba804fa31","https://campus.groupe-atlantic.com/","jxWBUIZoWaIag085brxLFKGFtlAF11RLqrH0TDsl7i8iXzcgi1UhF4mTB8Eju8Ko","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["signo","davidgeismar@yunoo.io","false","en","","EUR","","rise_up","true","nil","true","signo.no","nil","true","nil","nil","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod


  # heroku run bundle exec rake accounts:create_demo_account\["lecr","davidgeismar@yunoo.io","false","en","","EUR","","rise_up","true","nil","true","signo.no","nil","true","nil","nil","nil","nil","nil","nil","nil","nil"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["rya","davidgeismar@yunoo.io","nil","en","","GBP","","rise_up","true","nil","true","nil","https://www.publi-topex.com/images/LogoHeaderv2.png?v2","true","We enable people to thrive on the water by promoting safe boating and sailing in the UK. As a membership organisation, we provide world-leading training and publications and are the home of the British Sailing Team","education","nil","nil","nil","nil","production","aws"\] --app yunoo-b2c-prod

  # heroku run bundle exec rake accounts:create_demo_account\["mbs-education","davidgeismar@yunoo.io","nil","fr","","EUR","","moodle","true","nil","true","mbs-education.com","nil","true","nil","nil","nil","nil","nil","nil","",""\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_demo_account\["ibped","davidgeismar@yunoo.io","nil","fr","","EUR","","rise_up","true","nil","true","","nil","true","nil","nil","nil","nil","nil","nil","production","aws"\] --app yunoo-b2c-prod


  # IMPORTANT : AT THE MOMENT THIS SERVICE ONLY WORKS IN EN AND FR
  # MOVE TO NAMED ARGUMENTS IF POSSIBLE
  task :create_demo_account,
       %i[subdomain account_owner_email theme default_language_code extra_language_codes default_currency_code
          extra_currency_codes lms_type enterprise_features payment_processor with_payment_processor_sync company_domain logo_url openai context industry rise_up_public_api_key rise_up_private_api_key rise_up_base_url rise_up_sso_secret riseup_mode riseup_cloud] => [:environment] do |_task, args|
    extra_language_codes = if args[:extra_language_codes].blank?
                             []
                           else
                             args[:extra_language_codes].split(' ')
                           end
    extra_currency_codes = if args[:extra_currency_codes].blank?
                             []
                           else
                             args[:extra_currency_codes].split(' ')
                           end
    DemoAccountCreationService.call(
      subdomain: args[:subdomain],
      account_owner_email: args[:account_owner_email],
      default_language_code: args[:default_language_code],
      extra_language_codes:,
      default_currency_code: args[:default_currency_code],
      extra_currency_codes:,
      lms_type: args[:lms_type],
      theme: args[:theme] == 'nil' ? nil : args[:theme],
      enterprise_features: args[:enterprise_features] == 'true',
      logo_url: args[:logo_url] == 'nil' ? nil : args[:logo_url],
      company_domain: args[:company_domain] == 'nil' ? nil : args[:company_domain],
      payment_processor: args[:payment_processor] == 'nil' ? 'stripe' : args[:payment_processor],
      with_payment_processor_sync: args[:with_payment_processor_sync] == 'true',
      rise_up_public_api_key: args[:rise_up_public_api_key] == 'nil' ? ENV.fetch('DEMO_RISE_UP_PUBLIC_API_KEY') : args[:rise_up_public_api_key],
      rise_up_private_api_key: args[:rise_up_private_api_key] == 'nil' ? ENV.fetch('DEMO_RISE_UP_PRIVATE_API_KEY') : args[:rise_up_private_api_key],
      rise_up_base_url: args[:rise_up_base_url] == 'nil' ? ENV.fetch('DEMO_RISE_UP_LMS_BASE_URL') : args[:rise_up_base_url],
      rise_up_sso_secret: args[:rise_up_sso_secret] == 'nil' ? ENV.fetch('DEMO_RISE_UP_SSO_SECRET') : args[:rise_up_sso_secret],
      openai: args[:openai] == 'true',
      context: args[:context] == 'nil' ? nil : args[:context],
      industry: args[:industry] == 'nil' ? nil : args[:industry],
      riseup_mode: args[:riseup_mode] == 'nil' ? 'production' : args[:riseup_mode],
      riseup_cloud: args[:riseup_cloud] == 'nil' ? 'aws' : args[:riseup_cloud]
    )
  end

  task :create_demo_account_with_defaults_with_clearbit, %i[subdomain company_domain] => [:environment] do |_task, args|
    DemoAccountCreationService.call(
      subdomain: args[:subdomain],
      company_domain: args[:company_domain],
    )
  end

  task cleanup: [:environment] do
    # Find all the accounts older than yesterday, that are not status deployed or created
    # Destroy them
    Account.where('created_at < ?', 1.day.ago).where.not(status: %w[deployed created]).destroy_all
  end

  task :create_demo_accounts, %i[subdomains account_owner_email] => [:environment] do |_task, args|
    subdomains = args[:subdomains].split ' '
    subdomains.each do |subdomain|
      DemoAccountCreationService.call(
        subdomain:,
        account_owner_email: "davidgeismar+#{subdomain}@yunoo.io"
      )
    end
  end

  task block_accounts_with_expired_free_trial_and_unsubscribed: [:environment] do
    Account.where('end_free_trial_date < ?', Date.today).where(subscription_active: false).update_all(blocked: true)
  end

  # heroku run bundle exec rake accounts:create_account\["test-self-register","davidgeismar+my@yunoo.io","fr","EUR","three_sixty_learning","true","false"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_account\["leadershipandco","steph.auping@leadershipandco.com","en","USD","rise_up","true","false"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_account\["guillaume","guillaume@riseup.ai","fr","EUR","rise_up","true","false"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_account\["christophe","christophe@riseup.ai","fr","EUR","rise_up","true","false"\] --app yunoo-b2c-prod
  # heroku run bundle exec rake accounts:create_account\["martin","martin.federspil@riseup.ai","fr","EUR","rise_up","true","false"\] --app yunoo-b2c-prod

  task :create_account,
       %i[subdomain account_owner_email default_language_code default_currency_code lms_type enterprise_features
          self_register] => [:environment] do |_task, args|
    AccountCreationService.call(
      subdomain: args[:subdomain],
      account_owner_email: args[:account_owner_email],
      default_language_code: args[:default_language_code],
      default_currency_code: args[:default_currency_code],
      lms_type: args[:lms_type],
      enterprise_features: args[:enterprise_features] == 'true',
      self_register: args[:self_register] == 'true'
    )
  end

  task :add_currencies, %i[currencies account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    currency_codes = args[:currencies].split ' '
    currencies = Currency.where(code: currency_codes)
    currencies.each do |currency|
      AccountsCurrency.create!(
        currency:,
        account:
      )
    end
  end

  task :switch_default_currency, %i[currency_code account_name] => [:environment] do |_task, args|
    ActiveRecord::Base.transaction do
      account = Account.find_by_name(args[:account_name])
      currency = Currency.find_by(code: args[:currency_code])
      if currency.nil?
        currency = Currency.create!(
          code: args[:currency_code],
          name: args[:currency_code],
          country_code: args[:currency_code]
        )
      end
      old_default_currency = account.accounts_currencies.find_by(default: true)
      old_default_currency.update(default: false) if old_default_currency
      account.accounts_currencies.create!(
        currency:,
        account:,
        default: true
      )
    end
  end

  task migrate_lms_id: [:environment] do |_task, _args|
    [
      Course,
      Skill,
      Group,
      Program,
      Session
    ].each do |lms_resource_klass|
      lms_resource_klass.find_each do |lms_resource|
        lms_resource.lms_id = lms_resource._id
        lms_resource.save(validate: false)
      end
    end
  end
end
