FactoryBot.define do
  factory :lms_program_template, class: OpenStruct do
    _id { '5f58f89755fcd368997fbcf9' }
    name { "Parodontologie\n" }
    description { 'Un cours de parodonto' }
    author { 'test_author@gmail.com' }
    skills do
      %w[
        6047c9e69020ba729781ff77
        6047c9e23b18f72fa3a71222
        6047c9748dc7dd38d09799f7
      ]
    end
    elements do
      [
        { 'type' => 'email', 'subject' => 'Email introductif' },
        { 'type' => 'classroom',
          'title' => 'Une classe sur le trading' },
        { 'type' => 'assessment',
          'title' => 'Les actions binaires' },
        { '_id' => '604541c85bbec2473a962eeb', 'type' => 'course',
          'title' => "Convertir une variable d'un type à un autre" },
        { 'type' => 'classroom', 'title' => 'hello' },
        { '_id' => '604d26cadb61e238f542f2fa', 'type' => 'course',
          'title' => 'How to SSH using Linux or Mac' },
        { 'type' => 'certificationPDF', 'title' => 'hee' },
        { '_id' => '604541eb0ff9d8387b28828c', 'type' => 'course',
          'title' => 'Le système bancaire et les crypto monnaies' }
      ]
    end
  end
end
