FactoryBot.define do
  factory :member do
    name { Faker::Name.name }
    sequence(:email_address) { |n| "member#{n}@example.com" }
    password { "password" }
    role { :contractor }

    trait :owner do
      role { :owner }
    end

    trait :manager do
      role { :manager }
    end
  end
end
