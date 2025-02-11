require "active_support/core_ext/integer/time"
require(Rails.root.join('app', 'lib', 'custom_domain_cookie.rb'))

Rails.application.configure do
  config.after_initialize do
    Bullet.enable        = false
    Bullet.alert         = true
    Bullet.bullet_logger = true
    Bullet.console       = true
  # Bullet.growl         = true
    Bullet.rails_logger  = true
    Bullet.add_footer    = true
  end
  # Settings specified here will take precedence over those in config/application.rb.
  config.hosts << /.*\.ngrok\.io/
  config.hosts << /.*\.ngrok\.app/
  config.hosts << "riseup.lvh.me:3000"
  config.hosts << "alfa.lvh.me:3000"
  config.hosts << "ctiserv.lvh.me:3000"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me:3000"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me:3000"
  config.hosts << "bpi_france.lvh.me:3000"
  config.hosts << "gloeckner_schuhwerk.lvh.me:3000"
  config.hosts << "classilio.lvh.me:3000"
  config.hosts << "lumischool.lvh.me:3000"
  config.hosts << "aftrali.lvh.me:3000"
  config.hosts << "axa.lvh.me:3000"
  config.hosts << "moocit.lvh.me:3000"
  config.hosts << "callimedia.lvh.me:3000"
  config.hosts << "lifecycle.lvh.me:3000"
  config.hosts << "all_in_shop.lvh.me"
  config.hosts << "cloud-academy.lvh.me"
  config.hosts << "forma_vision.lvh.me:3000"
  config.hosts << "kumullus.lvh.me"
  config.hosts << "remoi.lvh.me"
  config.hosts << "aptilink.lvh.me"
  config.hosts << "demo-suba.lvh.me"
  config.hosts << "riseup_demo.lvh.me"
  config.hosts << "all-in-shop.lvh.me"
  config.hosts << "leadershipandco.lvh.me:3000"
  config.hosts << "premium.lvh.me"
  config.hosts << "reknow-university.lvh.me"
  config.hosts << "app.lvh.me"
  config.hosts << "moodle_demo.lvh.me"
  config.hosts << "handle_rise_up_expired_token.lvh.me"
  config.hosts << "riseup-demo.lvh.me"
  config.hosts << "rise_up_demo.lvh.me"
  config.hosts << "three_sixty_learning_demo.lvh.me"
  config.hosts << "ecocert.lvh.me"
  config.hosts << "aftral.lvh.me"
  config.hosts << "asn.lvh.me"
  config.hosts << "koida.lvh.me"
  config.hosts << "basic.lvh.me"
  config.hosts << "demo.lvh.me"
  config.hosts << "test-stripe-staging-7.lvh.me"
  config.hosts << "prestashop.lvh.me"
  config.hosts << "thetribe.lvh.me"
  config.hosts << "main_app.lvh.me"
  config.hosts << "opco2i.lvh.me"
  config.hosts << "centre-inffo.lvh.me"
  config.hosts << "afdas.lvh.me"
  config.hosts << "mcampus.lvh.me"
  config.hosts << "orangecyberdefense.lvh.me"
  config.hosts << "ocapiat.lvh.me"
  config.hosts << "constructys.lvh.me"
  config.hosts << "inpi.lvh.me"
  config.hosts << "tip-academy.lvh.me"
  config.hosts << "tip_academy.lvh.me"
  config.hosts << "tip.lvh.me"
  config.hosts << "semarchy.lvh.me"
  config.hosts <<  "multilingual.lvh.me"
  config.hosts <<  "with_search.lvh.me"
  config.hosts <<  "with_filters_on_homepage.lvh.me"
  config.hosts << "demo-sub.lvh.me"
  config.hosts << "demo-moodle.lvh.me"
  # INSERT_NEW_HOST
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "akakekaekeakaekee.lvh.me"
  config.hosts << "akakekaekeakaek.lvh.me"
  config.hosts << "patrickveri.lvh.me"
  config.hosts << "patrickveri.lvh.me"
  config.hosts << "ddbabaaiiadkdeddeedeeedd.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "histoires-de-slides.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "post.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "fredoutable.lvh.me"
  config.hosts << "fredoutade.lvh.me"
  config.hosts << "fredoutad.lvh.me"
  config.hosts << "fredouta.lvh.me"
  config.hosts << "fredout.lvh.me"
  config.hosts << "fredone.lvh.me"
  config.hosts << "fredo.lvh.me"
  config.hosts << "fredie.lvh.me"
  config.hosts << "fred.lvh.me"
  config.hosts << "frede.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "canvas-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "guillaume.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "test_cbf42571.lvh.me"
  config.hosts << "test_878d7ad4.lvh.me"
  config.hosts << "test_0befa1c7.lvh.me"
  config.hosts << "test_fa54d7b2.lvh.me"
  config.hosts << "test_8ef6c0a2.lvh.me"
  config.hosts << "test_ae1a3b8a.lvh.me"
  config.hosts << "test_subdomain.lvh.me"
  config.hosts << "test_subdomain.lvh.me"
  config.hosts << "laforet.lvh.me:3000"

  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "em_strasbourg_eu.lvh.me"
  config.hosts << "riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "riseup-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me"
  config.hosts << "360l-fr-eur-nomaglev-with-stripe-no-enterprise.lvh.me"
  config.hosts << "labrador-transparency.lvh.me"
  config.hosts << "labrador-transparency.lvh.me"
  config.hosts << "labrador-transparency.lvh.me"
  config.hosts << "labrador-transparency.lvh.me"
  config.hosts << "atoopharm.lvh.me"
  config.hosts << "atoopharm.lvh.me"
  config.hosts << "atoopharm.lvh.me"
  config.hosts << "atoopharm.lvh.me"
  config.hosts << "atoopharm.lvh.me"
  config.hosts << "ifpass-3.lvh.me"
  config.hosts << "ifpass.lvh.me"
  config.hosts << "ifpass-1.lvh.me"
  config.hosts << "ifpass-2.lvh.me"
  config.hosts << "ifpass.lvh.me"
  config.hosts << "aftrali.lvh.me"
  config.hosts << "arjjarrururcnncnc.lvh.me"
  config.hosts << "akakakark.lvh.me"
  config.hosts << "ajajajajaj.lvh.me"
  config.hosts << "isopa.lvh.me"
  config.hosts << "isopa.lvh.me"
  config.hosts << "isopa.lvh.me"
  config.hosts << "ahaha.lvh.me"
  config.hosts << "eurostar.lvh.me"
  config.hosts << "eurostar.lvh.me"
  config.hosts << "eurostar.lvh.me"
  config.hosts << "heeheh.lvh.me"
  config.hosts << "jdaaia.lvh.me"
  config.hosts << "moumiu.lvh.me"
  config.hosts << "kikiiik.lvh.me"
  config.hosts << "heehua.lvh.me"
  config.hosts << "ehahuaa.lvh.me"
  config.hosts << "finito.lvh.me"
  config.hosts << "memoi.lvh.me"
  config.hosts << "ahararhr.lvh.me"
  config.hosts << "arjjrjarr.lvh.me"
  config.hosts << "ajajrjarra.lvh.me"
  config.hosts << "fjajajjajararrara.lvh.me"
  config.hosts << "ejajajaj.lvh.me"
  config.hosts << "ajjajrarar.lvh.me"
  config.hosts << "ajrjar.lvh.me"
  config.hosts << "ajja.lvh.me"
  config.hosts << "yoour.lvh.me"
  config.hosts << "hellozkaka.lvh.me"
  config.hosts << "ahfhhvcc.lvh.me"
  config.hosts << "ahhfchc.lvh.me"
  config.hosts << "helloaaao.lvh.me"
  config.hosts << "test-self-register-1.lvh.me"
  config.hosts << "test-self-register.lvh.me"
  config.hosts << "safeteam-academy.lvh.me"
  config.hosts << "mathez-formation.lvh.me"
  config.hosts << "maikerddsinstitutef.lvh.me"
  config.hosts << "maikerddsinstitute.lvh.me"
  config.hosts << "maikersinsddtituter.lvh.me"
  config.hosts << "maikersinstituter.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikers-instiitute.lvh.me"
  config.hosts << "geismarid.lvh.me"
  config.hosts << "gesmarid.lvh.me"
  config.hosts << "geismari.lvh.me"
  config.hosts << "geismar.lvh.me"
  config.hosts << "maikersinstitute.lvh.me"
  config.hosts << "maikers.lvh.me"
  config.hosts << "top-solid.lvh.me"
  config.hosts << "michelin-2.lvh.me"
  config.hosts << "michelin.lvh.me"
  config.hosts << "wimi.lvh.me"
  config.hosts << "sinequa.lvh.me"
  config.hosts << "dormakaba3d73889.lvh.me"
  config.hosts << "michelin3d73889.lvh.me"
  config.hosts << "paribas3d73889.lvh.me"
  config.hosts << "paribas373889.lvh.me"
  config.hosts << "reknow-academy-288289.lvh.me"
  config.hosts << "reknow-academy-28828.lvh.me"
  config.hosts << "reknow-academy.lvh.me"
  config.hosts << "reknow-academy.lvh.me"
  config.hosts << "reknow-academy-4.lvh.me"
  config.hosts << "reknow-academy-4.lvh.me"
  config.hosts << "epc-groupe.lvh.me"
  config.hosts << "reworldmedia.lvh.me"
  config.hosts << "michelin23567.lvh.me"
  config.hosts << "michelin23567.lvh.me"
  config.hosts << "dormakaba123.lvh.me"
  config.hosts << "paribasuniq1e23939.lvh.me"
  config.hosts << "paribasuniq1e23939.lvh.me"
  config.hosts << "paribasuniq1e23939.lvh.me"
  config.hosts << "paribasuniq123939.lvh.me"
  config.hosts << "paribasuniq3439.lvh.me"
  config.hosts << "paribasuniq343.lvh.me"
  config.hosts << "paribasuniq34.lvh.me"
  config.hosts << "paribasuniq3.lvh.me"
  config.hosts << "frink-4ad0be20.lvh.me"
  config.hosts << "frink-0d73e7ae.lvh.me"
  config.hosts << "frink-c76a99f9.lvh.me"
  config.hosts << "frink-043f2718.lvh.me"
  config.hosts << "frink-fdc9bad3.lvh.me"
  config.hosts << "frink-f4f74bf8.lvh.me"
  config.hosts << "frink-5bba0791.lvh.me"
  config.hosts << "frink-8051bcef.lvh.me"
  config.hosts << "frink-437700c8.lvh.me"
  config.hosts << "frink-49f9ee21.lvh.me"
  config.hosts << "frink-ea2b493e.lvh.me"
  config.hosts << "frink-196e7bcf.lvh.me"
  config.hosts << "frink-0f699310.lvh.me"
  config.hosts << "frink-c27f7304.lvh.me"
  config.hosts << "frink-c4f63c31.lvh.me"
  config.hosts << "frink-4bf27073.lvh.me"
  config.hosts << "frink-4df0b0f6.lvh.me"
  config.hosts << "frink-723612ad.lvh.me"
  config.hosts << "frink-0f7ab58d.lvh.me"
  config.hosts << "frink-1981fe6d.lvh.me"
  config.hosts << "frink-fc10613b.lvh.me"
  config.hosts << "frink-5dd9d7af.lvh.me"
  config.hosts << "frink-83c7127e.lvh.me"
  config.hosts << "frink-ef153589.lvh.me"
  config.hosts << "frink-2d8bf6aa.lvh.me"
  config.hosts << "frink-398e41f7.lvh.me"
  config.hosts << "frink-3d44297d.lvh.me"
  config.hosts << "frink-9d36dfdf.lvh.me"
  config.hosts << "frink-0bac9386.lvh.me"
  config.hosts << "frink-7b653523.lvh.me"
  config.hosts << "frink-12595722.lvh.me"
  config.hosts << "frink-002dcbe1.lvh.me"
  config.hosts << "frink-25771fcd.lvh.me"
  config.hosts << "frink-96f44bff.lvh.me"
  config.hosts << "frink-01d33d7c.lvh.me"
  config.hosts << "frink-221ee5b4.lvh.me"
  config.hosts << "frink-7ce490a5.lvh.me"
  config.hosts << "frink-c2ea88dd.lvh.me"
  config.hosts << "frink-c2ea88dd.lvh.me"
  config.hosts << "frink-7f08f5a1.lvh.me"
  config.hosts << "frink-f20e5eec.lvh.me"
  config.hosts << "frink-3f33ff62.lvh.me"
  config.hosts << "frink-e00ccca9.lvh.me"
  config.hosts << "frink-3f02b983.lvh.me"
  config.hosts << "frink-0b339121.lvh.me"
  config.hosts << "frink-a922e0d8.lvh.me"
  config.hosts << "frink-8787bc43.lvh.me"
  config.hosts << "frink-9fb6dea8.lvh.me"
  config.hosts << "frink.lvh.me"
  config.hosts << "stupeflix.lvh.me"
  config.hosts << "paribasuniq.lvh.me"
  config.hosts << "paribas.lvh.me"
  config.hosts << "paribas.lvh.me"
  config.hosts << "paribas.lvh.me"
  config.hosts << "paribas.lvh.me"
  config.hosts << "paribas.lvh.me"
  config.hosts << "paribas.lvh.me"
  config.hosts << "paribas.lvh.me"
  config.hosts << "test.lvh.me"
  config.hosts << "renault-test-d180ec21.lvh.me"
  config.hosts << "renault-test-ec8749f6.lvh.me"
  config.hosts << "renault-test.lvh.me"
  config.hosts << "renault-test.lvh.me"
  config.hosts << "renault-test.lvh.me"
  config.hosts << "renault-test.lvh.me"
  config.hosts << "remulus-b175b240.lvh.me"
  config.hosts << "remulus-37338af6.lvh.me"
  config.hosts << "remulus-1a3fb801.lvh.me"
  config.hosts << "remulus-67feecd5.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "remulus.lvh.me"
  config.hosts << "alstom.lvh.me"
  config.hosts << "alstom.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "axa.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "dnssimple.lvh.me"
  config.hosts << "openai.lvh.me"
  config.hosts << "openai.lvh.me"
  config.hosts << "openai.lvh.me"
  config.hosts << "openai.lvh.me"
  config.hosts << "demo-moodlfrrigeee.lvh.me"
  config.hosts << "demo-moodlfrri.lvh.me"
  config.hosts << "demo-moodlfrri.lvh.me"
  config.hosts << "demo-moodlfrri.lvh.me"
  config.hosts << "demo-moodle-9.lvh.me"
  config.hosts << "demo-moodli.lvh.me"
  config.hosts << "multilingual.lvh.me"
  config.hosts << "with_search.lvh.me"
  config.hosts << "with_filters_on_homepage.lvh.me"
  config.hosts << "fresh.lvh.me"
  config.hosts << "fresh2.lvh.me"
  config.hosts << "classic.lvh.me"
  config.hosts << "yallah.lvh.me:3000"
  config.hosts << "hec.lvh.me:3000"
  config.hosts << "360l-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me:3000"
  config.hosts << "test_ae1a3b8a.lvh.me:3000"
  config.hosts << "test_fa54d7b2.lvh.me:3000"
  config.hosts << "test_878d7ad4.lvh.me:3000"
  config.hosts << "riseup-en-zar-maglev-with-paystack-enterprise.lvh.me:3000"


  # In the development environment your application's code is reloaded on
  # every request. This slows down response time but is perfect for development
  # since you don't have to restart the web server when you make code changes.
  config.cache_classes = false

  # Do not eager load code on boot.
  config.eager_load = false

  config.reconfirmable = false


  # ngrok http -region eu -hostname=yunoo.eu.ngrok.io 3000
  config.hosts << 'yunoo.eu.ngrok.io'

  config.reconfirmable = false

  # Show full error reports.
  config.consider_all_requests_local = true
  config.action_controller.asset_host = 'http://localhost:3000'
  config.action_mailer.asset_host = config.action_controller.asset_host

  # Enable/disable caching. By default caching is disabled.
  # Run rails dev:cache to toggle caching.
    # Enable/disable caching. By default caching is disabled.
  # Run rails dev:cache to toggle caching.
  config.cache_store = :redis_cache_store, {
    url: "#{ ENV['REDIS_URL'] }/0"
  }
  if Rails.root.join('tmp', 'caching-dev.txt').exist?
    config.action_controller.perform_caching = true
    config.action_controller.enable_fragment_cache_logging = true
    config.public_file_server.headers = {
      'Cache-Control' => "public, max-age=#{2.days.to_i}"
    }
  elsif Rails.root.join('tmp', 'caching-dev-data.txt').exist?
    config.action_controller.perform_caching = true
  else
    config.cache_store = :null_store
    config.action_controller.perform_caching = false
  end

  # Store uploaded files on the local file system (see config/storage.yml for options).
  config.active_storage.service = :local

  config.active_job.queue_adapter = :sidekiq
  # Don't care if the mailer can't send.
  config.action_mailer.raise_delivery_errors = false

  config.action_mailer.perform_caching = false

  config.action_mailer.preview_path = "#{Rails.root}/app/mailer_previews"

  # Print deprecation notices to the Rails logger.
  config.active_support.deprecation = :log

  # Raise exceptions for disallowed deprecations.
  config.active_support.disallowed_deprecation = :raise

  # Tell Active Support which deprecation messages to disallow.
  config.active_support.disallowed_deprecation_warnings = []

  # Raise an error on page load if there are pending migrations.
  config.active_record.migration_error = :page_load

  # Highlight code that triggered database queries in logs.
  config.active_record.verbose_query_logs = true

  # Debug mode disables concatenation and preprocessing of assets.
  # This option may cause significant delays in view rendering with a large
  # number of complex assets.
  config.assets.debug = true

  # Suppress logger output for asset requests.
  config.assets.quiet = true

  # Raises error for missing translations.
  # config.action_view.raise_on_missing_translations = true

  # Use an evented file watcher to asynchronously detect changes in source code,
  # routes, locales, etc. This feature depends on the listen gem.
  config.file_watcher = ActiveSupport::EventedFileUpdateChecker
  config.action_mailer.delivery_method = :letter_opener
  config.action_mailer.perform_deliveries = true
  config.action_mailer.default_url_options = { host: 'http://localhost:3000/' }

  config.log_level = :debug
  logger = ActiveSupport::Logger.new(STDOUT)
  logger.formatter = config.log_formatter
  config.logger = ActiveSupport::TaggedLogging.new(logger)

  config.middleware.use CustomDomainCookie, '.lvh.me'

  config.session_store :cookie_store, key: 'yunoo_dev', :domain => '.lvh.me'

  # view components
  config.generators.test_framework = :rspec
  config.view_component.generate_distinct_locale_files = true
  config.view_component.generate.sidecar = true

  # https://github.com/thoughtbot/administrate/issues/2091#issuecomment-1705118174
  config.assets.css_compressor = nil
end
