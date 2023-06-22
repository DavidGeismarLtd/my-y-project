module MaglevSupport
  extend ActiveSupport::Concern

  included do
    ## associations ##
    has_one :maglev_site, class_name: 'Maglev::Site', as: :siteable, dependent: :destroy

    ## callbacks ##
    after_update :update_maglev_site
  end

  def update_maglev_site
    return unless maglev_site && (subdomain_previously_changed? || domain_previously_changed?)

    maglev_site.update(domain: full_domain)
  end
end
