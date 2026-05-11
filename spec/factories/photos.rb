FactoryBot.define do
  factory :photo do
    association :issue

    after(:build) do |photo|
      photo.file.attach(
        io: StringIO.new("fake image data"),
        filename: "test.jpg",
        content_type: "image/jpeg"
      )
    end
  end
end
