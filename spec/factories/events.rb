FactoryBot.define do
  factory :event do
    association :issue
    association :member
    action { :created }
    to_value { "open" }
  end
end
