class ButtonSecondaryComponent < ViewComponent::Base
  attr_accessor :text, :link, :options

  def initialize(text, link = '#', options = {})
    self.text = text
    self.link = link
    self.options = options
  end
end
