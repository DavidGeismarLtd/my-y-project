class StripeSessionsController < ApiController
  def create
    # TODO, replace image with a dynamic one
    # TODO, replace redirect domain with the production one
    @training = Training.find(create_params[:training_id])
    session = StripeSessionsCreator.new(
      product_name: @training.title,
      product_image_url: 'https://picsum.photos/640/360',
      amount: @training.price_in_cents,
      quantity: 1,
      host: Rails.env.production? ? 'zedental.herokuapp.com' : 'localhost:3000'
    ).perform

    render json: { id: session.id }.to_json
  end

  private

  def create_params
    params.require(:stripe_session).transform_keys { |k| k.underscore.to_sym }.permit(%i(training_id)).to_hash.symbolize_keys
  end
end
