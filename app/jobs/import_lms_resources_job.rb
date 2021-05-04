class ImportLmsResourcesJob < ApplicationJob
  queue_as :default

  def perform(*_args)
    service = Sync360Service.call
  rescue Learning360::ApiResponseError => e
    if e.message == 'missing_company_id'
      flash[:error] = "Veuillez renseignez vos identifiants d'API 360Learning dans l'onglet configuration globale"
    elsif %w[invalid_company_id invalid_api_key].include?(e.message)
      flash[:error] = "Vos identifiants d'api 360Learning sont invalides"
    end
  rescue StandardError => e
    Sentry.capture_exception(exception)
    flash[:error] = "Une erreur est survenue, veuillez contacter l'équipe technique"
  end
end
