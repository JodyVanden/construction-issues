require "rails_helper"

RSpec.describe Project, type: :model do
  describe "validations" do
    it "is valid with required attributes" do
      expect(build(:project)).to be_valid
    end

    it "requires name" do
      expect(build(:project, name: nil)).not_to be_valid
    end

    it "requires created_by" do
      expect(build(:project, created_by: nil)).not_to be_valid
    end

    it "normalizes name by stripping whitespace" do
      project = create(:project, name: "  Collins St  ")
      expect(project.name).to eq("Collins St")
    end
  end

  describe "status enum" do
    it "defaults to active" do
      expect(build(:project).status).to eq("active")
    end

    it "supports all statuses" do
      %w[active completed archived].each do |status|
        expect(build(:project, status:)).to be_valid
      end
    end
  end

  describe "associations" do
    it "increments the creator's projects_count" do
      owner = create(:member, :owner)
      expect { create(:project, created_by: owner) }.to change { owner.reload.projects_count }.by(1)
    end
  end
end
