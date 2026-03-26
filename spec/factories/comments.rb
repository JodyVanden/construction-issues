FactoryBot.define do
  factory :comment do
    sequence(:body) { |n| "Comment body #{n}" }
    association :issue
    association :member
  end
end
