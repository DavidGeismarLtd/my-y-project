# test/components/previews/example_component_preview.rb
class ProductComponentPreview < BaseComponentPreview
  layout "preview"
  def with_organization
    render(ProductComponent.new(organization: Organization.first, currency: "EUR", product: Product.find(210)))
  end

  def render_base_version
    render(ProductComponent.new(currency: "EUR", product: Product.find(210)))
  end

  def without_price
    render(
      ProductComponent.new(
          product: Product.find(210),
          currency: "EUR",
          show_price: false
        )
      )
  end

end
