FactoryBot.define do
  factory :location do
    sequence(:name) { |n| "Location #{n}" }
    sequence(:code) { |n| "LOC-#{n.to_s.rjust(3, "0")}" }
    association :project
  end
end
