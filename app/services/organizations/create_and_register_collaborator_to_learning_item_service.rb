module Organizations
  class CreateAndRegisterCollaboratorToLearningItemService < ApplicationService
    attr_accessor(
      :organization,
      :collaborator,
      :product,
      :learning_item,
      :locale
    )

    def initialize(organization:, collaborator:, product:, learning_item:, locale: 'fr')
      self.organization = organization
      self.collaborator = collaborator
      self.product = product
      self.learning_item = learning_item
      self.locale = locale
      super()
    end

    def call
      create_collaborator!
      register_collaborator_to_learning_item!
    end

    private

    def create_collaborator!
      ::LmsUserCreationService.call(
        user: collaborator,
        groups: groups,
        locale: locale
      )
    end

    def register_collaborator_to_learning_item!
      RegisterCollaboratorToLearningItemService.call(
        learning_item: learning_item,
        product: product,
        collaborator: collaborator,
        organization: organization
      )
    end

    def groups
      @groups ||= FindGroupAutomationsService.call([learning_item])
    end
  end
end
