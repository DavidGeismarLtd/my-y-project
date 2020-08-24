class StripeSessionsController < ApiController
  def create
    @training = Training.find(create_params['trainingId'])
    session = StripeSessionsCreator.new(
      @training.title,
      @training.price_in_cents,
      1,
      Rails.env.production? ? 'https://www.zendental.com' : 'localhost:3000'
    ).perform

    render json: { id: session.id }.to_json
  end

  private

  def create_params
    params.require(:stripe_session).permit(['trainingId'])
  end
end
