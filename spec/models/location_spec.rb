require "rails_helper"

RSpec.describe Location, type: :model do
  describe "validations" do
    it "is valid with required attributes" do
      expect(build(:location)).to be_valid
    end

    it "requires name" do
      expect(build(:location, name: nil)).not_to be_valid
    end

    it "requires code" do
      expect(build(:location, code: nil)).not_to be_valid
    end

    it "requires code to be unique within project" do
      project = create(:project)
      create(:location, project:, code: "L1")
      expect(build(:location, project:, code: "L1")).not_to be_valid
    end

    it "allows same code in different projects" do
      create(:location, code: "L1")
      expect(build(:location, code: "L1")).to be_valid
    end
  end

  describe "normalizations" do
    it "upcases the code" do
      location = create(:location, code: "l3-3b")
      expect(location.code).to eq("L3-3B")
    end

    it "strips whitespace from name" do
      location = create(:location, name: "  Level 3  ")
      expect(location.name).to eq("Level 3")
    end
  end

  describe "associations" do
    it "increments the project's locations_count" do
      project = create(:project)
      expect { create(:location, project:) }.to change { project.reload.locations_count }.by(1)
    end
  end
end
