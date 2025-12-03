# frozen_string_literal: true

FactoryBot.define do
  factory :maglev_site, class: Maglev::Site do
    name { 'My awesome site' }
    handle { 'awesome-site' }
    theme_id { 'classic' }
    locales { [{ label: 'English', prefix: 'en' }, { label: 'French', prefix: 'fr' }] }
    domain { 'subdomain.lvh.me' }
    siteable { Account.first || create(:account) }
  end
end
