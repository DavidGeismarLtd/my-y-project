module TenantSetter
  extend ActiveSupport::Concern
  included do
    set_current_tenant_through_filter
    before_action :set_current_tenant_by_subdomain_and_domain
  end
  def set_current_tenant_by_subdomain_and_domain
    puts("------------------#{request.domain}-----------------------")
    puts("------------------#{subdomain}-----------------------")

    @current_account = ::Cache::Service.instance.fetch("current_account__#{request.domain}__#{subdomain}",
                                                       expires_in: 12.hours) do
      Account.includes(
        :shop,
        { global_config: { global_configs_languages: :language } },
        app_style: [
          { app_logo_attachment: :blob },
          { app_favicon_attachment: :blob },
          { app_logo_footer_attachment: :blob }
        ]
      )
             .find_by(
               domain: request.domain,
               subdomain:
             )
    end

    redirect_to ENV.fetch('BASE_APP', nil), allow_other_host: true unless @current_account

    set_current_tenant(@current_account)
  end
end
