if Rails.env.production? || Rails.env.staging? || Rails.env.preview?
  Sentry.init do |config|
    config.dsn = ENV['SENTRY_DSN']
    # this doesnt work and blocks the errors
    # config.before_send = lambda do |event, hint|
    #   event.user = { id: current_user.id } if current_user
    #   event
    # end

    config.environment = Rails.env

    config.send_default_pii = true
    # report exceptions rescued by ActionDispatch::ShowExceptions or ActionDispatch::DebugExceptions middlewares
    # the default value is true
    config.rails.report_rescued_exceptions = true

    # this gem also provides a new breadcrumb logger that accepts instrumentations from ActiveSupport
    # it's not activated by default, but you can enable it with
    config.breadcrumbs_logger = [:active_support_logger]

    # To activate performance monitoring, set one of these options.
    # We recommend adjusting the value in production:
    config.traces_sample_rate = 0.5
    # or
    config.traces_sampler = lambda do |_context|
      true
    end
  end
end
