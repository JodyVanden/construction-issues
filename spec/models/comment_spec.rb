require "rails_helper"

RSpec.describe Comment, type: :model do
  describe "validations" do
    it "is valid with required attributes" do
      expect(build(:comment)).to be_valid
    end

    it "requires body" do
      expect(build(:comment, body: nil)).not_to be_valid
    end

    it "requires body to be non-blank after normalization" do
      expect(build(:comment, body: "   ")).not_to be_valid
    end

    it "normalizes body by stripping whitespace" do
      comment = create(:comment, body: "  Great work  ")
      expect(comment.body).to eq("Great work")
    end
  end

  describe "associations" do
    it "increments issue comments_count" do
      issue = create(:issue)
      expect { create(:comment, issue:) }.to change { issue.reload.comments_count }.by(1)
    end
  end
end
