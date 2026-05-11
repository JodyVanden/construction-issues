require "rails_helper"

RSpec.describe Photo, type: :model do
  describe "validations" do
    it "requires an attached file" do
      photo = Photo.new(issue: create(:issue))
      expect(photo).not_to be_valid
    end
  end

  describe "associations" do
    it "increments issue photos_count on save" do
      issue = create(:issue)
      photo = issue.photos.new
      photo.file.attach(
        io: StringIO.new("fake image data"),
        filename: "test.jpg",
        content_type: "image/jpeg"
      )
      expect { photo.save! }.to change { issue.reload.photos_count }.by(1)
    end
  end
end
