class AddIdentifierToFrequentlyAskedQuestions < ActiveRecord::Migration[7.0]
     
  def make_unique(identifier, account_id)
    suffix = 0
    original_identifier = identifier
    while FrequentlyAskedQuestion.where(identifier: identifier, account_id: account_id).exists?
      suffix += 1
      identifier = "#{identifier.first(27)}-#{suffix}"
    end
    identifier
  end  
  def change
    add_column :frequently_asked_questions, :identifier, :string
    add_index :frequently_asked_questions, [:identifier, :account_id], unique: true

    FrequentlyAskedQuestion.find_each do |faq|
      account = faq.account
      default_language_title = faq.send("yunoo_title_#{account.default_language_code}")
      if default_language_title.present?
        identifier = default_language_title.parameterize.first(29)
        identifier = make_unique(identifier, account.id) if FrequentlyAskedQuestion.where(identifier: identifier, account_id: account.id).exists?
        faq.update!(identifier: identifier)
        next
      end
      account.alternate_languages_codes.each do |alternate_lang_code|
        alternate_title = faq.send("yunoo_title_#{alternate_lang_code}")
        if alternate_title.present?
          identifier = alternate_title.parameterize.first(29)
          identifier = make_unique(identifier, account.id)  if FrequentlyAskedQuestion.where(identifier: identifier, account_id: account.id).exists?
          faq.update!(identifier: identifier)
          break
        end
      end
    end
  end
end
