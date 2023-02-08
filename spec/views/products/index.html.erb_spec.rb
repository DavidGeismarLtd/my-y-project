require 'rails_helper'
require 'spec_helper'

# todo
describe 'products/index.html.erb' do
  let(:account) do
    create(:account)
  end

  let!(:global_config) { create(:global_config, show_filters_on_homepage:, enable_search:, account:) }
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    I18n.locale = :fr
    # apply this to all view spec
    view.class.class_eval do
      include ViewMethodsMock
    end
    allow(view).to receive(:skills).and_return([])
    allow(view).to receive(:languages).and_return([])
    allow(view).to receive(:categories).and_return([])
    assign(:page, OpenStruct.new(seo_title: nil))
    assign(:editables, { 'title' => OpenStruct.new(value: ''), 'subtitle' => OpenStruct.new(value: '') })
    # render
  end

  context 'by default' do
    let(:show_filters_on_homepage) { false }
    let(:enable_search) { false }
    it 'doesnt render the filters' do
      skip 'Not yet implemented'
      expect(rendered).not_to have_text('filters')
    end
    it 'doesnt render the search' do
      skip 'Not yet implemented'
      expect(rendered).not_to have_text('Rechercher des formations')
    end

    it 'renders the products' do
      skip 'Not yet implemented'
      expect(rendered).to have_text('Rechercher des formations')
    end
  end
  context 'with filters on homepage activated' do
    let(:show_filters_on_homepage) { true }
    let(:enable_search) { false }
    it 'renders the filters' do
      skip 'Not yet implemented'
      expect(rendered).to have_text('filters')
    end
  end

  context 'with search activated' do
    let(:show_filters_on_homepage) { false }
    let(:enable_search) { true }
    it 'renders the search' do
      skip 'Not yet implemented'
      expect(rendered).to have_text('Rechercher des formations')
    end
  end
end
