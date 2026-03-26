FactoryBot.define do
  factory :project do
    sequence(:name) { |n| "Project #{n}" }
    address { Faker::Address.street_address }
    status { :active }
    association :created_by, factory: :member
  end
end
