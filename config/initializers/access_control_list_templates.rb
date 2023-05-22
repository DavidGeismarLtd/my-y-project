class AccessControlListTemplates
  def self.account_owner_level
    {
      "three_sixty_learning/path": { edit: true, show: true, update: true, index: true},
      "three_sixty_learning/group":{ edit: true, show: true, update: true, index: true},
      "three_sixty_learning/course":{ edit: true, show: true, update: true, index: true},
      "three_sixty_learning/program": { edit: true, show: true, update: true, index: true},
      "three_sixty_learning/session":{ edit: true, show: true, update: true, index: true},
      page:{ edit: true, show: true, update: true, index: true},
      subscription: {index: true, show: true},
      skill: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      author: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      ticket: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      manager: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      product: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      argument: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      category: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      customer: { edit: true, show: true, update: true, index: true},
      app_style: { edit: true, show: true, update: true, index: true},
      testimonial: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      organization: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      registration: { show: true, index: true, export: true },
      global_config: { edit: true, show: true, update: true, index: true },
      billing_detail: { edit: true, show: true, update: true, index: true },
      request: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      payment_transaction: { edit: true, show: true, export: true },
      frequently_asked_question: { new: true, create: true, destroy: true, edit: true, update: true, show: true, index: true },
      training_budget_transaction: { new: true, show: true, create: true, index: true},
    }
  end
end