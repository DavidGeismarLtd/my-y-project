module Organizations
  class RegisterCollaboratorsToLearningItemService < ApplicationService
    attr_accessor(
      :organization,
      :organization_owner,
      :collaborators,
      :product,
      :learning_item,
      :locale
    )

    def initialize(
      organization_id:,
      organization_owner_id:,
      collaborator_ids:,
      product_id:,
      learning_item_global_id:,
      locale: 'fr'
    )
      self.organization = Organization.find(organization_id)
      self.organization_owner = User.find(organization_owner_id)
      self.collaborators = Collaborator.where(id: collaborator_ids)
      self.product = Product.find(product_id)
      self.learning_item = GlobalID::Locator.locate(learning_item_global_id)
      self.locale = locale
      super()
    end

    def call
      collaborators.each do |collaborator|
        create_and_register_collaborator!(collaborator)
        add_success(collaborator, learning_item)
      rescue RegisterCollaboratorToLearningItemError => e
        errors.push(e)
      end
      send_recap_email
    end

    protected

    def add_success(collaborator, learning_item)
      successes.push(
        OpenStruct.new(
          collaborator: collaborator,
          learning_item: learning_item
        )
      )
    end

    def errors
      @errors ||= []
    end

    def successes
      @successes ||= []
    end

    def create_and_register_collaborator!(collaborator)
      CreateAndRegisterCollaboratorToLearningItemService.call(
        organization: organization,
        collaborator: collaborator,
        product: product,
        learning_item: learning_item,
        locale: locale
      )
    end

    def send_recap_email
      Organizations::RegisterCollaboratorsMailer.with(
        organization_owner: organization_owner,
        errors: errors,
        successes: successes
      ).recap.deliver
    end
  end
end
