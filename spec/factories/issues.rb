FactoryBot.define do
  factory :issue do
    sequence(:title) { |n| "Issue #{n}" }
    category { :structural }
    severity { :major }
    reported_at { Time.current }
    association :project
    association :location
    association :reported_by, factory: :member
  end
end
