require 'rails_helper'

RSpec.describe Product, type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :with_en_language)
  end
  let!(:product1) do
    create(
      :product,
      account:,
      publication_status: { en: true, fr: true },
      yunoo_title_fr: 'Titre Français',
      yunoo_title_en: 'English Title',
      headline_fr: 'Accroche Français',
      headline_en: 'Headline Title',
      short_description_fr: 'Courte Description Fr',
      short_description_en: 'Short description EN',
      description_fr: 'Description FR',
      description_en: 'Description EN'
    )
  end
  let!(:product2) do
    create(
      :product,
      account:,
      publication_status: { en: true, fr: false },
      yunoo_title_fr: 'Titre Français',
      yunoo_title_en: 'English Title',
      headline_fr: 'Accroche Français',
      headline_en: 'Headline Title',
      short_description_fr: 'Courte Description Fr',
      short_description_en: 'Short description EN',
      description_fr: 'Description FR',
      description_en: 'Description EN'
    )
  end
  let!(:product3) do
    create(
      :product,
      account:,
      publication_status: { en: false, fr: true },
      yunoo_title_fr: 'Titre Français',
      yunoo_title_en: 'English Title',
      headline_fr: 'Accroche Français',
      headline_en: 'Headline Title',
      short_description_fr: 'Courte Description Fr',
      short_description_en: 'Short description EN',
      description_fr: 'Description FR',
      description_en: 'Description EN'
    )
  end
  let!(:product4) do
    create(
      :product,
      account:,
      publication_status: { en: false, fr: false },
      yunoo_title_fr: 'Titre Français',
      yunoo_title_en: 'English Title',
      headline_fr: 'Accroche Français',
      headline_en: 'Headline Title',
      short_description_fr: 'Courte Description Fr',
      short_description_en: 'Short description EN',
      description_fr: 'Description FR',
      description_en: 'Description EN'
    )
  end

  context "when given ['fr', 'en']" do
    it "returns products that are published in both 'fr' and 'en' languages" do
      expect(Product.published_in_all_given_locales(%w[fr en])).to match_array([product1])
    end
  end

  context "when given ['en']" do
    it "returns products that are published in 'en' language" do
      expect(Product.published_in_all_given_locales(['en'])).to match_array([product1, product2])
    end
  end

  context "when given ['fr']" do
    it "returns products that are published in 'fr' language" do
      expect(Product.published_in_all_given_locales(['fr'])).to match_array([product1, product3])
    end
  end
end
