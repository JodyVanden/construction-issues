require "rails_helper"

RSpec.describe Issue::ReferenceGenerator do
  describe ".call" do
    it "generates ISS-001 for the first issue in a project" do
      project = create(:project)
      expect(described_class.call(project)).to eq("ISS-001")
    end

    it "increments based on the highest existing reference" do
      project  = create(:project)
      location = create(:location, project:)
      member   = create(:member)

      create(:issue, project:, location:, reported_by: member) # ISS-001

      expect(described_class.call(project)).to eq("ISS-002")
    end

    it "uses separate sequences per project" do
      project_a = create(:project)
      project_b = create(:project)
      location_a = create(:location, project: project_a)
      member = create(:member)

      create(:issue, project: project_a, location: location_a, reported_by: member) # ISS-001

      expect(described_class.call(project_b)).to eq("ISS-001")
    end
  end
end
