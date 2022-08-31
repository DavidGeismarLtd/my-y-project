module Organizations
  class RegisterCollaboratorToLearningItemsService < ApplicationService
    attr_accessor(
      :organization,
      :organization_owner,
      :collaborator,
      :learning_item_global_product_ids,
      :locale
    )

    # learning_item_global_ids_product_ids
    # ["%{learning_item_global_id}-%{product_id}"]
    def initialize(
      organization:,
      organization_owner:,
      collaborator:,
      learning_item_global_product_ids:,
      locale: 'fr'
    )
      self.organization = organization
      self.organization_owner = organization_owner
      self.collaborator = collaborator
      self.learning_item_global_product_ids = learning_item_global_product_ids
      self.locale = locale
      super()
    end

    def call
      learning_item_global_product_ids.each do |learning_item_global_ids_product_ids|
        learning_item_global_id, product_id = learning_item_global_ids_product_ids.split('-')
        register_collaborator_to_learning_item(product_id, learning_item_global_id)
        add_success(learning_item_global_id)
      rescue ::Organizations::RegisterCollaboratorToLearningItemError => e
        errors.push(e)
      end
      send_recap_email
    end

    private

    def add_success(learning_item_global_id)
      successes.push(
        OpenStruct.new(
          collaborator: collaborator,
          learning_item: GlobalID::Locator.locate(learning_item_global_id)
        )
      )
    end

    def successes
      @successes ||= []
    end

    def errors
      @errors ||= []
    end

    def register_collaborator_to_learning_item(product_id, learning_item_global_id)
      CreateAndRegisterCollaboratorToLearningItemService.call(
        organization: organization,
        collaborator: collaborator,
        product: Product.find(product_id),
        learning_item: GlobalID::Locator.locate(learning_item_global_id)
      )
    end

    def send_recap_email
      RegisterCollaboratorsMailer.with(
        organization_owner: organization_owner,
        errors: errors,
        successes: successes
      ).recap.deliver
    end
  end
end
