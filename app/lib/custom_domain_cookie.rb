# Custom Domain Cookie
#
# Set the cookie domain to the custom domain if it's present
class CustomDomainCookie
  def initialize(app, default_domain)
    @app = app
    @default_domain = default_domain
  end

  def call(env)
    host = env['HTTP_HOST'].split(':').first
    domain = if custom_domain?(host)
               if host == 'localhost'
                 host
               else
                 ".#{host.split('.')[-2..-1].join('.')}"
               end
             else
               "#{@default_domain}"
             end
    env['rack.session.options'][:domain] = domain

    @app.call(env)
  end

  def custom_domain?(host)
    host !~ /#{@default_domain.sub(/^\./, '')}/i
  end
end
