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

  def create_maglev_site(theme:)
    Maglev::Pro::GenerateSite.call(
      siteable: self,
      theme_id: theme,
      preset_id: 'default',
      name: "#{name}'s site",
      domain: full_domain,
      locales: languages.map do |language|
        Maglev::Site::Locale.new(label: language.name.capitalize, prefix: language.code)
      end.sort_by { |language| language.prefix == default_language_code ? 0 : 1 },
      interpolator_context: {
        account: slice(:name, :human_name, :email)
      }
    ).tap { |site| self.maglev_site = site }
  end
end
