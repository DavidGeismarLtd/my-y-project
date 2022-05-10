class RegisterCollaboratorsService < ApplicationService
  def initialize(business_manager_id, collaborator_ids, product_id, learning_item_global_id)
    @business_manager_id = business_manager_id
    @collaborator_ids = collaborator_ids
    @product_id = product_id
    @learning_item_global_id = learning_item_global_id
    @product_learning_items = [{
      product_id: product_id,
      learning_item_global_id: learning_item_global_id
    }]
  end

  def call
    @errors = []
    @collaborator_ids.each do |collaborator_id|

      credit = BusinessCredit.find_by(
        status: 'valid',
        learning_item_id: learning_item.id,
        learning_item_type: learning_item.class.to_s
      )
      if credit
        LmsUserCreationService.call(
          user_id: collaborator_id,
          product_learning_items: @product_learning_items ,
          locale: 'fr'
        )
        HandleProductsService.call(
          user_id: collaborator_id,
          products: @product_learning_items,
          payment_transaction_id: @payment_transaction_id
        )
      else
        collaborator = Collobarator.find(collaborator_id)
        raise Exceptions::InsufficientCreditErrorForOperation.new(
          unsufficient_credit_error_message(collaborator)
          collaborator,
          learning_item
        )
      end
    rescue Exceptions::FindOrCreateCollaboratorOn360ServiceError, Exceptions::InsufficientCreditErrorForOperation,
          Exceptions::RegisterCollaboratorToSessionError => e
     @errors.push(
       build_error(e)
     )
    end
    RegisterCollaboratorsMailer.with(
     business_manager: BusinessManager.find(@business_manager_id),
     account: account,
     errors: @errors
   ).recap.deliver
  end

  def build_error(exception)
   base_params = {
     collaborator: exception.collaborator,
     message: exception.message
   }
   return base_params unless exception.respond_to?(:learning_item)

   base_params.merge!(
     learning_item: exception.learning_item
   )
 end

 def account
   @account ||= business_manager.account
 end

 def business_manager
   @business_manager ||= BusinessManager.find(@business_manager_id)
 end

 def learning_item
   @learning_item ||= GlobalID::Locator.find(@learning_item_global_id)
 end

 def product
   @product ||= Product.find(@product_id)
 end

  def unsufficient_credit_error_message(collaborator)
      return "Insufficient credits to register #{collaborator.full_name} to #{product.yunoo_title} (#{session.startDate} - #{session.endDate})" if learning_item.is_a?(Session)

      "Insufficient credits to register #{collaborator.full_name} to #{product.yunoo_title}"
  end
end
