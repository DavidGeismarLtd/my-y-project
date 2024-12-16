json.id @account.id
json.created_at @account.created_at
json.human_name @account.human_name
json.url @account.full_domain_with_protocol
json.demo_status @account.demo_status
json.url @account.full_domain
json.email @account.email
json.name @account.name
json.main_language @account.default_language_code
# Map languages to an array of codes
json.alternate_languages @account.alternate_languages_codes
# Map currencies to an array of codes
json.main_currency @account.default_currency_code
json.alternate_currencies @account.alternate_currencies_codes
